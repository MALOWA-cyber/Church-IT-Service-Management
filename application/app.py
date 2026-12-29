"""Church IT Service and Support Management System — milestone 3."""
from datetime import timedelta
import hashlib
from functools import wraps

from flask import Flask, abort, flash, g, redirect, render_template, request, session, url_for
from flask_wtf.csrf import CSRFProtect
from werkzeug.security import check_password_hash, generate_password_hash
from werkzeug.middleware.proxy_fix import ProxyFix
import mysql.connector

from db import connect, load_config

STATUSES = ("Open", "Assigned", "In Progress", "Resolved", "Closed")
PRIORITIES = ("Critical", "High", "Medium", "Low")
CATEGORY_ROUTING = {
    "Computer Hardware": "IT Department",
    "Computer Software": "IT Department",
    "Network and Internet": "IT Department",
    "Camera and Livestreaming": "Media and Livestreaming",
    "Microphone and Audio Equipment": "Sound and Audio-Visual",
    "Auditorium Lighting": "Sound and Audio-Visual",
    "Parking Lot Lighting": "Security",
    "Other Technical Issues": "IT Department",
}
ROLE_SCOPE = {
    "Requester": "Your submitted requests",
    "Technician": "Your active ticket assignments",
    "Department Supervisor": "Tickets routed to your department",
    "System Administrator": "All support tickets",
    "Church Management": "Organization-wide aggregate reporting",
}

# Only these fictional seeded identities can be selected in the public demo.
DEMO_ROLES = {
    "Requester": "office@example.invalid",
    "Technician": "media-tech@example.invalid",
    "Department Supervisor": "media-supervisor@example.invalid",
    "System Administrator": "admin@example.invalid",
    "Church Management": "manager@example.invalid",
}
DEMO_GET_ENDPOINTS = frozenset({"index", "login", "dashboard", "ticket_detail", "assets", "users", "reports", "static", "health"})
DEMO_POST_ENDPOINTS = frozenset({"demo_enter", "logout", "report_export"})


def create_app():
    app = Flask(__name__)
    config = load_config()
    public_demo = config["APP_MODE"] == "public_demo"
    if public_demo:
        # Railway terminates HTTPS; trust one forwarding proxy for scheme only.
        app.wsgi_app = ProxyFix(app.wsgi_app, x_proto=1)
    app.config.update(
        PUBLIC_DEMO=public_demo,
        SECRET_KEY=config["SECRET_KEY"],
        SESSION_COOKIE_HTTPONLY=True,
        SESSION_COOKIE_SAMESITE="Lax",
        SESSION_COOKIE_SECURE=public_demo,
        PERMANENT_SESSION_LIFETIME=timedelta(minutes=30),
        MAX_CONTENT_LENGTH=64 * 1024,
    )
    CSRFProtect(app)
    dummy_hash = None if public_demo else generate_password_hash("not-a-real-user-password")

    def get_db():
        if "db" not in g:
            g.db = connect(config)
        return g.db

    @app.teardown_appcontext
    def close_db(error=None):
        db = g.pop("db", None)
        if db is not None:
            db.close()

    def rows(sql, params=()):
        cursor = get_db().cursor(dictionary=True)
        try:
            cursor.execute(sql, params)
            return cursor.fetchall()
        finally:
            cursor.close()

    def audit(action, user_id=None):
        db = get_db()
        cursor = db.cursor()
        try:
            cursor.execute(
                """INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, details)
                   VALUES (%s, %s, 'session', NULL, NULL)""", (user_id, action)
            )
            db.commit()
        except mysql.connector.Error:
            db.rollback()
            raise
        finally:
            cursor.close()

    @app.before_request
    def load_user():
        g.user = None
        if public_demo:
            # Deny by default, including GETs to editing forms and all mutation routes.
            if request.endpoint is not None:
                allowed = DEMO_GET_ENDPOINTS if request.method in ("GET", "HEAD") else DEMO_POST_ENDPOINTS if request.method == "POST" else frozenset()
                if request.endpoint not in allowed:
                    abort(403)
            if request.endpoint in ("health", "static"):
                return
            role = session.get("demo_role")
            if isinstance(role, str) and role in DEMO_ROLES:
                result = rows("""SELECT u.user_id,u.full_name,u.email,u.department_id,
                    r.role_name,d.department_name FROM users u
                    JOIN roles r ON r.role_id=u.role_id JOIN departments d ON d.department_id=u.department_id
                    WHERE u.email=%s AND r.role_name=%s""", (DEMO_ROLES[role], role))
                if result:
                    g.user = result[0]
                else:
                    session.clear()
            return
        if session.get("user_id") is not None:
            result = rows(
                """SELECT u.user_id, u.full_name, u.email, u.department_id, u.password_hash,
                          r.role_name, d.department_name
                   FROM users u JOIN roles r ON r.role_id = u.role_id
                   JOIN departments d ON d.department_id = u.department_id
                   WHERE u.user_id = %s AND u.is_active = TRUE""", (session["user_id"],)
            )
            if (result and result[0]["role_name"] in ROLE_SCOPE
                    and session.get("auth_version") == hashlib.sha256(result[0]["password_hash"].encode()).hexdigest()):
                g.user = result[0]
                g.user.pop("password_hash", None)
            else:
                session.clear()

    def login_required(view):
        @wraps(view)
        def wrapped(*args, **kwargs):
            if g.user is None:
                return redirect(url_for("login"))
            return view(*args, **kwargs)
        return wrapped

    @app.get("/health")
    def health():
        # Readiness checks the separate database and existence of all five seeded identities.
        if public_demo:
            for role, email in DEMO_ROLES.items():
                if not rows("""SELECT u.user_id FROM users u JOIN roles r ON r.role_id=u.role_id
                    WHERE u.email=%s AND r.role_name=%s""", (email, role)):
                    return "Not ready", 503
            if not rows("SELECT ticket_id FROM tickets LIMIT 1"):
                return "Not ready", 503
        return "OK", 200

    @app.post("/demo/enter")
    def demo_enter():
        if not public_demo:
            abort(404)
        role = request.form.get("role", "")
        if role not in DEMO_ROLES:
            abort(400)
        session.clear()
        session["demo_role"] = role
        session.permanent = True
        return redirect(url_for("dashboard"))

    @app.get("/")
    def index():
        return redirect(url_for("dashboard" if g.user else "login"))

    @app.route("/login", methods=("GET", "POST"))
    def login():
        if public_demo:
            return render_template("demo_entry.html", roles=DEMO_ROLES)
        if g.user:
            return redirect(url_for("dashboard"))
        if request.method == "POST":
            email = request.form.get("email", "").strip().lower()
            password = request.form.get("password", "")
            if not email or not password or len(email) > 255 or len(password) > 256:
                flash("Invalid email or password.", "error")
                return render_template("login.html"), 401
            result = rows(
                """SELECT u.user_id, u.password_hash, u.is_active, r.role_name
                   FROM users u JOIN roles r ON r.role_id = u.role_id WHERE u.email = %s""",
                (email,),
            )
            user = result[0] if result else None
            try:
                valid = check_password_hash(user["password_hash"] if user else dummy_hash, password)
            except ValueError:
                valid = False
            if user and user["is_active"] and valid and user["role_name"] in ROLE_SCOPE:
                audit("LOGIN_SUCCESS", user["user_id"])
                session.clear()
                session["user_id"] = user["user_id"]
                session["auth_version"] = hashlib.sha256(user["password_hash"].encode()).hexdigest()
                session.permanent = True
                return redirect(url_for("dashboard"))
            audit("LOGIN_FAILED")
            flash("Invalid email or password.", "error")
            return render_template("login.html"), 401
        return render_template("login.html")

    @app.post("/logout")
    @login_required
    def logout():
        user_id = g.user["user_id"]
        session.clear()
        if not public_demo:
            audit("LOGOUT", user_id)
        return redirect(url_for("login"))

    def ticket_scope():
        role = g.user["role_name"]
        uid = g.user["user_id"]
        if role == "Requester":
            where, params = "t.requester_id = %s", (uid,)
        elif role == "Technician":
            where, params = """EXISTS (SELECT 1 FROM ticket_assignments a
                WHERE a.ticket_id = t.ticket_id AND a.assigned_to = %s AND a.ended_at IS NULL)""", (uid,)
        elif role == "Department Supervisor":
            where, params = "t.department_id = %s", (g.user["department_id"],)
        elif role in {"System Administrator", "Church Management"}:
            where, params = "1 = 1", ()
        else:
            abort(403)

        return where, params

    @app.get("/dashboard")
    @login_required
    def dashboard():
        role = g.user["role_name"]
        where, params = ticket_scope()
        # The WHERE fragment is selected solely from constants above.
        # All user-specific values are passed as bound SQL parameters.
        summary = rows(f"""SELECT COUNT(*) AS total,
            COALESCE(SUM(t.status IN ('Open','Assigned','In Progress')),0) AS unresolved,
            COALESCE(SUM(t.status IN ('Resolved','Closed')),0) AS completed,
            ROUND(AVG(CASE WHEN t.resolved_at IS NOT NULL
              THEN TIMESTAMPDIFF(MINUTE,t.created_at,t.resolved_at)/60.0 END),2) AS avg_hours
            FROM tickets t WHERE {where}""", params)[0]
        counts = rows(f"""SELECT t.status, COUNT(*) AS amount FROM tickets t
            WHERE {where} GROUP BY t.status""", params)
        lookup = {item["status"]: int(item["amount"]) for item in counts}
        distribution = [{"status": status, "count": lookup.get(status, 0)} for status in STATUSES]
        total = int(summary["total"])
        for item in distribution:
            item["width"] = round(item["count"] * 100 / total) if total else 0
        summary["rate"] = round(int(summary["completed"]) * 100 / total, 1) if total else 0
        # Management receives aggregate data only in this milestone.
        tickets = [] if role == "Church Management" else rows(
            f"""SELECT t.ticket_id, t.subject, d.department_name, t.priority, t.status, t.created_at
            FROM tickets t JOIN departments d ON d.department_id = t.department_id
            WHERE {where} ORDER BY t.created_at DESC,t.ticket_id DESC LIMIT 20""", params)
        return render_template("dashboard.html", summary=summary, distribution=distribution,
                               tickets=tickets, scope=ROLE_SCOPE[role], role=role)

    @app.route("/tickets/new", methods=("GET", "POST"))
    @login_required
    def new_ticket():
        # Enforce RBAC on the server, not just the navigation.
        if g.user["role_name"] != "Requester":
            abort(403)
        categories = rows("SELECT category_id, category_name FROM ticket_categories ORDER BY category_name")
        categories = [c for c in categories if c["category_name"] in CATEGORY_ROUTING]
        if request.method == "POST":
            subject = request.form.get("subject", "").strip()
            description = request.form.get("description", "").strip()
            selected = request.form.get("category_id", "")
            category = next((c for c in categories if str(c["category_id"]) == selected), None)
            if not (5 <= len(subject) <= 150 and 10 <= len(description) <= 4000 and category):
                flash("Enter a valid category, a subject (5–150 characters), and a description (10–4,000 characters).", "error")
                return render_template("new_ticket.html", categories=categories, routing=CATEGORY_ROUTING), 400
            destination = CATEGORY_ROUTING[category["category_name"]]
            departments = rows("SELECT department_id FROM departments WHERE department_name = %s", (destination,))
            if not departments:
                abort(503)
            db = get_db()
            cursor = db.cursor()
            try:
                # The ticket, event and audit record commit together or not at all.
                cursor.execute("""INSERT INTO tickets
                    (requester_id, department_id, category_id, subject, description, priority, status)
                    VALUES (%s, %s, %s, %s, %s, 'Medium', 'Open')""",
                    (g.user["user_id"], departments[0]["department_id"], category["category_id"], subject, description))
                ticket_id = cursor.lastrowid
                cursor.execute("""INSERT INTO ticket_events
                    (ticket_id, actor_user_id, event_type, old_status, new_status, event_note)
                    VALUES (%s, %s, 'CREATED', NULL, 'Open', 'Ticket submitted and routed')""",
                    (ticket_id, g.user["user_id"]))
                cursor.execute("""INSERT INTO audit_logs
                    (actor_user_id, action, entity_type, entity_id, details)
                    VALUES (%s, 'TICKET_CREATED', 'ticket', %s, 'Requester submitted ticket')""",
                    (g.user["user_id"], ticket_id))
                db.commit()
            except Exception:
                db.rollback()
                raise
            finally:
                cursor.close()
            flash(f"Ticket #{ticket_id} submitted successfully.", "success")
            return redirect(url_for("ticket_detail", ticket_id=ticket_id))
        return render_template("new_ticket.html", categories=categories, routing=CATEGORY_ROUTING)

    @app.get("/tickets/<int:ticket_id>")
    @login_required
    def ticket_detail(ticket_id):
        if g.user["role_name"] == "Church Management":
            abort(403)
        where, params = ticket_scope()
        matches = rows(f"""SELECT t.ticket_id, t.subject, t.description, t.priority, t.status,
                t.created_at, t.department_id, t.resolution_summary, d.department_name, c.category_name
            FROM tickets t
            JOIN departments d ON d.department_id = t.department_id
            JOIN ticket_categories c ON c.category_id = t.category_id
            WHERE t.ticket_id = %s AND ({where})""", (ticket_id, *params))
        if not matches:
            abort(404)
        ticket = matches[0]
        role = g.user["role_name"]
        supervisor = role == "Department Supervisor"
        technician = role == "Technician"
        assignment = rows("""SELECT u.full_name, a.assigned_to FROM ticket_assignments a
            JOIN users u ON u.user_id = a.assigned_to
            WHERE a.ticket_id = %s AND a.ended_at IS NULL""", (ticket_id,))
        candidates = []
        if supervisor and ticket["status"] in ("Open", "Assigned", "In Progress"):
            candidates = rows("""SELECT u.user_id, u.full_name FROM users u
                JOIN roles r ON r.role_id = u.role_id
                WHERE r.role_name = 'Technician' AND u.is_active = TRUE AND u.department_id = %s
                ORDER BY u.full_name""", (ticket["department_id"],))
        events = rows("""SELECT e.event_type, e.old_status, e.new_status, e.created_at
            FROM ticket_events e WHERE e.ticket_id = %s ORDER BY e.created_at, e.event_id""", (ticket_id,))
        return render_template("ticket_detail.html", ticket=ticket,
            assignment=assignment[0] if assignment else None, candidates=candidates,
            supervisor=supervisor, technician=technician, priorities=PRIORITIES, events=events)

    @app.post("/tickets/<int:ticket_id>/workflow")
    @login_required
    def ticket_workflow(ticket_id):
        role = g.user["role_name"]
        action = request.form.get("action", "")
        uid = g.user["user_id"]
        # Administration is deliberately read-only for ticket workflow.
        if role not in ("Department Supervisor", "Technician"):
            abort(403)
        if (role == "Department Supervisor" and action not in ("assign", "close")) or (
                role == "Technician" and action not in ("start", "resolve")):
            abort(403)

        db = get_db()
        cursor = db.cursor(dictionary=True)
        try:
            # Lock the parent ticket to serialize workflow updates.
            cursor.execute("""SELECT ticket_id, department_id, status, priority
                FROM tickets WHERE ticket_id = %s FOR UPDATE""", (ticket_id,))
            ticket = cursor.fetchone()
            if not ticket:
                abort(404)
            cursor.execute("""SELECT assignment_id, assigned_to FROM ticket_assignments
                WHERE ticket_id = %s AND ended_at IS NULL FOR UPDATE""", (ticket_id,))
            assignment = cursor.fetchone()
            if role == "Department Supervisor" and ticket["department_id"] != g.user["department_id"]:
                abort(404)
            if role == "Technician" and (not assignment or assignment["assigned_to"] != uid):
                abort(404)

            old = ticket["status"]
            note = None
            if action == "assign":
                if old not in ("Open", "Assigned", "In Progress"):
                    abort(409)
                priority = request.form.get("priority", "")
                selected = request.form.get("technician_id", "")
                if priority not in PRIORITIES or not selected.isascii() or not selected.isdigit() or len(selected) > 10:
                    abort(400)
                cursor.execute("""SELECT u.user_id FROM users u JOIN roles r ON r.role_id = u.role_id
                    WHERE u.user_id = %s AND u.department_id = %s AND u.is_active = TRUE
                    AND r.role_name = 'Technician' FOR SHARE""", (int(selected), ticket["department_id"]))
                assignee = cursor.fetchone()
                if not assignee:
                    abort(400)
                # Reassignment ends the old assignment before creating a new one.
                if assignment and assignment["assigned_to"] == assignee["user_id"]:
                    new = old
                    note = "Existing technician retained; priority reviewed."
                    event = "PRIORITY_REVIEWED"
                else:
                    if assignment:
                        cursor.execute("UPDATE ticket_assignments SET ended_at = CURRENT_TIMESTAMP WHERE assignment_id = %s", (assignment["assignment_id"],))
                    cursor.execute("""INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by)
                        VALUES (%s, %s, %s)""", (ticket_id, assignee["user_id"], uid))
                    new = "Assigned"
                    event = "REASSIGNED" if assignment else "ASSIGNED"
                    note = "Ticket assigned by department supervisor."
                cursor.execute("UPDATE tickets SET status = %s, priority = %s WHERE ticket_id = %s", (new, priority, ticket_id))
            elif action == "start":
                if old != "Assigned":
                    abort(409)
                new, event, note = "In Progress", "WORK_STARTED", "Technician began work."
                cursor.execute("UPDATE tickets SET status = %s WHERE ticket_id = %s", (new, ticket_id))
            elif action == "resolve":
                if old != "In Progress":
                    abort(409)
                resolution = request.form.get("resolution", "").strip()
                if not 10 <= len(resolution) <= 4000:
                    flash("Enter a resolution summary of 10–4,000 characters.", "error")
                    db.rollback()
                    return redirect(url_for("ticket_detail", ticket_id=ticket_id))
                new, event, note = "Resolved", "RESOLVED", "Technician documented resolution."
                cursor.execute("""UPDATE tickets SET status = %s, resolution_summary = %s,
                    resolved_at = CURRENT_TIMESTAMP WHERE ticket_id = %s""", (new, resolution, ticket_id))
            else:  # Supervisor closure after reviewing resolution.
                if old != "Resolved":
                    abort(409)
                new, event, note = "Closed", "CLOSED", "Supervisor reviewed and closed ticket."
                cursor.execute("""UPDATE tickets SET status = %s, closed_at = CURRENT_TIMESTAMP
                    WHERE ticket_id = %s""", (new, ticket_id))
                if assignment:
                    cursor.execute("UPDATE ticket_assignments SET ended_at = CURRENT_TIMESTAMP WHERE assignment_id = %s", (assignment["assignment_id"],))

            cursor.execute("""INSERT INTO ticket_events
                (ticket_id, actor_user_id, event_type, old_status, new_status, event_note)
                VALUES (%s, %s, %s, %s, %s, %s)""", (ticket_id, uid, event, old, new, note))
            cursor.execute("""INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, details)
                VALUES (%s, %s, 'ticket', %s, %s)""", (uid, "TICKET_" + event, ticket_id, note))
            db.commit()
        except BaseException:
            db.rollback()
            raise
        finally:
            cursor.close()
        flash("Ticket updated successfully.", "success")
        return redirect(url_for("ticket_detail", ticket_id=ticket_id))


    @app.errorhandler(mysql.connector.Error)
    def database_error(error):
        # Show no DB connection details or secrets to the browser.
        app.logger.error("Database request failed (error %s)", error.errno)
        message = "Demo database temporarily unavailable. Please try again later." if public_demo else "Database unavailable. Check your local MySQL service."
        return render_template("error.html", message=message), 503

    @app.after_request
    def security_headers(response):
        response.headers["Cache-Control"] = "no-store"
        if public_demo:
            response.headers["Strict-Transport-Security"] = "max-age=31536000"
            response.headers["Referrer-Policy"] = "same-origin"
        response.headers["X-Content-Type-Options"] = "nosniff"
        response.headers["X-Frame-Options"] = "DENY"
        response.headers["Content-Security-Policy"] = "default-src 'self'; style-src 'self' 'unsafe-inline'; frame-ancestors 'none'; form-action 'self'; base-uri 'self'"
        return response

    from asset_inventory import register_asset_routes
    register_asset_routes(app, get_db, rows, login_required)

    from user_management import register_user_routes
    register_user_routes(app, get_db, rows, login_required)

    from service_reporting import register_report_routes
    register_report_routes(app, get_db, rows, login_required)

    return app

if __name__ == "__main__":
    create_app().run(host="127.0.0.1", port=5000, debug=False)
