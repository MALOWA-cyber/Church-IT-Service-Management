"""Administrator-only inventory module for the local educational prototype."""
import re
from flask import abort, flash, g, redirect, render_template, request, url_for
import mysql.connector

ASSET_STATUSES = ("Operational", "Maintenance", "Retired")

def register_asset_routes(app, get_db, rows, login_required):
    def require_admin():
        if g.user["role_name"] != "System Administrator":
            abort(403)

    @app.get("/assets")
    @login_required
    def assets():
        require_admin()
        inventory = rows("""SELECT a.asset_id, a.asset_tag, a.asset_name, a.asset_type,
            a.location, a.status, d.department_name
            FROM assets a JOIN departments d ON d.department_id = a.department_id
            ORDER BY a.asset_tag""")
        summary = {status: sum(a["status"] == status for a in inventory)
                   for status in ASSET_STATUSES}
        return render_template("assets.html", inventory=inventory, summary=summary)

    @app.route("/assets/new", methods=("GET", "POST"))
    @app.route("/assets/<int:asset_id>/edit", methods=("GET", "POST"))
    @login_required
    def asset_form(asset_id=None):
        require_admin()
        departments = rows("SELECT department_id, department_name FROM departments ORDER BY department_name")
        allowed_departments = {str(d["department_id"]): d["department_id"] for d in departments}
        existing = {}
        if asset_id is not None:
            matches = rows("""SELECT asset_id, asset_tag, asset_name, asset_type,
                department_id, location, status FROM assets WHERE asset_id = %s""", (asset_id,))
            if not matches:
                abort(404)
            existing = matches[0]
        if request.method == "POST":
            values = {k: request.form.get(k, "").strip() for k in (
                "asset_tag","asset_name","asset_type","department_id","location","status")}
            values["asset_tag"] = values["asset_tag"].upper()
            valid = (
                re.fullmatch(r"[A-Z0-9][A-Z0-9_-]{1,49}", values["asset_tag"])
                and 2 <= len(values["asset_name"]) <= 120
                and 2 <= len(values["asset_type"]) <= 80
                and 2 <= len(values["location"]) <= 120
                and values["department_id"] in allowed_departments
                and values["status"] in ASSET_STATUSES
            )
            if not valid:
                flash("Check the required fields, asset tag, department and status.", "error")
                return render_template("asset_form.html", asset=values, asset_id=asset_id,
                    departments=departments, statuses=ASSET_STATUSES), 400
            params = (values["asset_tag"], values["asset_name"], values["asset_type"],
                allowed_departments[values["department_id"]], values["location"], values["status"])
            db = get_db()
            cursor = db.cursor(dictionary=True)
            try:
                if asset_id is None:
                    cursor.execute("""INSERT INTO assets (asset_tag, asset_name, asset_type,
                        department_id, location, status) VALUES (%s,%s,%s,%s,%s,%s)""", params)
                    changed_id = cursor.lastrowid
                    action = "ASSET_CREATED"
                    details = "Asset registered; status=" + values["status"]
                else:
                    cursor.execute("SELECT status FROM assets WHERE asset_id = %s FOR UPDATE", (asset_id,))
                    previous = cursor.fetchone()
                    if not previous:
                        abort(404)
                    cursor.execute("""UPDATE assets SET asset_tag=%s, asset_name=%s, asset_type=%s,
                        department_id=%s, location=%s, status=%s WHERE asset_id=%s""",
                        (*params, asset_id))
                    changed_id = asset_id
                    action = "ASSET_UPDATED"
                    details = "Asset details updated; status=" + previous["status"] + " -> " + values["status"]
                cursor.execute("""INSERT INTO audit_logs (actor_user_id,action,entity_type,entity_id,details)
                    VALUES (%s,%s,'asset',%s,%s)""", (g.user["user_id"],action,changed_id,details))
                db.commit()
            except mysql.connector.IntegrityError as exc:
                db.rollback()
                if exc.errno == 1062:
                    flash("That asset tag already exists. Choose a unique tag.", "error")
                    return render_template("asset_form.html", asset=values, asset_id=asset_id,
                        departments=departments, statuses=ASSET_STATUSES), 409
                raise
            except BaseException:
                db.rollback()
                raise
            finally:
                cursor.close()
            flash("Equipment record saved successfully.", "success")
            return redirect(url_for("assets"))
        return render_template("asset_form.html", asset=existing, asset_id=asset_id,
            departments=departments, statuses=ASSET_STATUSES)
