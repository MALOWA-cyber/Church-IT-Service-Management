"""Aggregate operational reports, authorized CSV export and audit logging."""
import csv
import io
from flask import abort, g, render_template, Response, url_for, current_app

COMPLETED = ("Resolved", "Closed")
STATUSES = ("Open", "Assigned", "In Progress", "Resolved", "Closed")
PRIORITIES = ("Critical", "High", "Medium", "Low")
ALLOWED = ("System Administrator", "Church Management")
DEPARTMENT_SQL = """SELECT d.department_name, COUNT(t.ticket_id) AS total,
    COALESCE(SUM(t.status IN ('Open','Assigned','In Progress')),0) AS unresolved,
    COALESCE(SUM(t.status IN ('Resolved','Closed')),0) AS completed,
    COALESCE(SUM(t.priority='Critical' AND t.status IN ('Open','Assigned','In Progress')),0) AS critical_open,
    COALESCE(SUM(t.priority='High' AND t.status IN ('Open','Assigned','In Progress')),0) AS high_open,
    ROUND(AVG(CASE WHEN t.resolved_at IS NOT NULL
       THEN TIMESTAMPDIFF(MINUTE,t.created_at,t.resolved_at)/60.0 END),2) AS avg_hours
    FROM departments d LEFT JOIN tickets t ON t.department_id=d.department_id
    GROUP BY d.department_id,d.department_name ORDER BY d.department_name"""

def department_report(rows):
    results = rows(DEPARTMENT_SQL)
    for r in results:
        for key in ("total","unresolved","completed","critical_open","high_open"):
            r[key] = int(r[key])
        r["rate"] = round(r["completed"] * 100 / r["total"],1) if r["total"] else None
    return results

def csv_cell(value):
    # Prevent spreadsheet formula interpretation of text fields.
    if isinstance(value,str) and value.lstrip().startswith(("=","+","-","@","\t","\r","\n")):
        return "'" + value
    return value

def register_report_routes(app,get_db,rows,login_required):
    def require_role():
        if g.user["role_name"] not in ALLOWED:
            abort(403)

    @app.get("/reports")
    @login_required
    def reports():
        require_role()
        departments = department_report(rows)
        totals = {k:sum(r[k] for r in departments) for k in ("total","unresolved","completed","critical_open","high_open")}
        totals["rate"] = round(totals["completed"]*100/totals["total"],1) if totals["total"] else 0
        categories = rows("""SELECT c.category_name AS label,COUNT(t.ticket_id) AS amount
            FROM ticket_categories c LEFT JOIN tickets t ON t.category_id=c.category_id
            GROUP BY c.category_id,c.category_name ORDER BY amount DESC,c.category_name""")
        status_rows = rows("SELECT status AS label,COUNT(*) AS amount FROM tickets GROUP BY status")
        priority_rows = rows("SELECT priority AS label,COUNT(*) AS amount FROM tickets GROUP BY priority")
        def fill_order(data, labels):
            lookup = {r["label"]:int(r["amount"]) for r in data}
            return [{"label":label,"amount":lookup.get(label,0)} for label in labels]
        statuses = fill_order(status_rows,STATUSES)
        priorities = fill_order(priority_rows,PRIORITIES)
        for group in (categories,statuses,priorities):
            for r in group:
                r["width"] = round(int(r["amount"])*100/totals["total"]) if totals["total"] else 0
        return render_template("service_reports.html",departments=departments,totals=totals,
            categories=categories,statuses=statuses,priorities=priorities)

    @app.post("/reports/export")
    @login_required
    def report_export():
        require_role()
        data = department_report(rows)
        buffer = io.StringIO(newline="")
        writer = csv.writer(buffer)
        writer.writerow(["support_department","total_tickets","unresolved_tickets","completed_tickets",
            "completion_rate_pct","critical_unresolved","high_unresolved","avg_resolution_hours"])
        for r in data:
            writer.writerow([csv_cell(r["department_name"]),r["total"],r["unresolved"],r["completed"],
                r["rate"],r["critical_open"],r["high_open"],r["avg_hours"]])
        # Public exports are read-only; no audit writes to the shared demo database.
        if current_app.config["PUBLIC_DEMO"]:
            return Response(buffer.getvalue().encode("utf-8-sig"), content_type="text/csv; charset=utf-8",
                headers={"Content-Disposition":'attachment; filename="department_service_report.csv"'})
        db = get_db()
        cursor = db.cursor()
        try:
            cursor.execute("""INSERT INTO audit_logs (actor_user_id,action,entity_type,entity_id,details)
                VALUES (%s,'REPORT_EXPORTED','report',NULL,%s)""",
                (g.user["user_id"],"Aggregate department report exported; department rows="+str(len(data))))
            db.commit()
        except BaseException:
            db.rollback()
            raise
        finally:
            cursor.close()
        # UTF-8 BOM improves Excel compatibility; no identities or ticket descriptions.
        return Response(buffer.getvalue().encode("utf-8-sig"), content_type="text/csv; charset=utf-8",
            headers={"Content-Disposition":'attachment; filename="department_service_report.csv"'})
