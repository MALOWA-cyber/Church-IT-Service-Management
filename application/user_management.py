"""Synthetic account administration for the local educational prototype."""
import re
from flask import abort, flash, g, redirect, render_template, request, url_for
from werkzeug.security import generate_password_hash
import mysql.connector

ADMIN = "System Administrator"
ROLES = ("Requester", "Technician", "Department Supervisor", "Church Management")

def register_user_routes(app, get_db, rows, login_required):
    def require_admin():
        if g.user["role_name"] != ADMIN:
            abort(403)

    @app.get("/users")
    @login_required
    def users():
        require_admin()
        accounts = rows("""SELECT u.user_id,u.full_name,u.email,u.is_active,
            r.role_name,d.department_name FROM users u
            JOIN roles r ON r.role_id=u.role_id JOIN departments d ON d.department_id=u.department_id
            ORDER BY u.full_name""")
        return render_template("users.html", accounts=accounts,
            active=sum(bool(u["is_active"]) for u in accounts))

    @app.route("/users/new", methods=("GET","POST"))
    @app.route("/users/<int:user_id>/edit", methods=("GET","POST"))
    @login_required
    def user_form(user_id=None):
        require_admin()
        roles = rows("SELECT role_id,role_name FROM roles ORDER BY role_name")
        role_map = {r["role_id"]: r["role_name"] for r in roles}
        editable = {str(r["role_id"]):r["role_name"] for r in roles if r["role_name"] in ROLES}
        departments = rows("SELECT department_id,department_name FROM departments ORDER BY department_name")
        dept_map = {str(d["department_id"]):d["department_name"] for d in departments}
        existing = {}
        if user_id is not None:
            result = rows("""SELECT user_id,full_name,email,role_id,department_id,is_active
                FROM users WHERE user_id=%s""", (user_id,))
            if not result:
                abort(404)
            existing = result[0]
            if role_map.get(existing["role_id"]) not in ROLES or not existing["email"].endswith("@example.invalid"):
                abort(403)

        def form(values, status=200):
            return render_template("user_form.html", account=values,user_id=user_id,
                roles=editable,departments=departments), status

        if request.method != "POST":
            return form(existing)
        values = {k:request.form.get(k,"").strip() for k in ("full_name","email","role_id","department_id","is_active")}
        values["email"] = values["email"].lower()
        password = request.form.get("password","")
        confirm = request.form.get("confirm","")
        valid = (
            2 <= len(values["full_name"]) <= 120
            and len(values["email"]) <= 255
            and re.fullmatch(r"[a-z0-9][a-z0-9._+-]*@example\.invalid", values["email"])
            and values["role_id"] in editable and values["department_id"] in dept_map
            and values["is_active"] in ("0","1")
            and (not password and not confirm or 16 <= len(password) <= 256 and password == confirm)
        )
        if not valid or (user_id is None and not password):
            flash("Check account fields and matching passwords (16–256 characters for new or changed passwords).", "error")
            return form(values,400)
        new_role, new_department = int(values["role_id"]), int(values["department_id"])
        enabled = values["is_active"] == "1"
        hashed = generate_password_hash(password) if password else None
        db = get_db()
        cursor = db.cursor(dictionary=True)
        try:
            if user_id is None:
                cursor.execute("""INSERT INTO users (full_name,email,role_id,department_id,is_active,password_hash)
                    VALUES (%s,%s,%s,%s,%s,%s)""", (values["full_name"],values["email"],new_role,new_department,enabled,hashed))
                target_id = cursor.lastrowid
                action = "USER_CREATED"
                details = f"Role={editable[values['role_id']]}; active={enabled}"
            else:
                cursor.execute("""SELECT user_id,email,role_id,department_id,is_active
                    FROM users WHERE user_id=%s FOR UPDATE""", (user_id,))
                old = cursor.fetchone()
                if not old:
                    abort(404)
                if role_map.get(old["role_id"]) not in ROLES or not old["email"].endswith("@example.invalid"):
                    abort(403)
                # Re-enabling requires a fresh password, invalidating previous login sessions.
                if enabled and not old["is_active"] and not hashed:
                    db.rollback()
                    flash("Set and confirm a new password before reactivating an account.", "error")
                    return form(values,400)
                if not enabled or old["role_id"] != new_role or old["department_id"] != new_department:
                    cursor.execute("""SELECT assignment_id FROM ticket_assignments
                        WHERE assigned_to=%s AND ended_at IS NULL LIMIT 1 FOR SHARE""", (user_id,))
                    if cursor.fetchone():
                        db.rollback()
                        flash("Resolve or reassign this user's active tickets before changing their access.", "error")
                        return form(values,409)
                cursor.execute("""UPDATE users SET full_name=%s,email=%s,role_id=%s,department_id=%s,
                    is_active=%s,password_hash=COALESCE(%s,password_hash) WHERE user_id=%s""",
                    (values["full_name"],values["email"],new_role,new_department,enabled,hashed,user_id))
                target_id = user_id
                action = ("USER_ENABLED" if enabled else "USER_DISABLED") if bool(old["is_active"]) != enabled else "USER_UPDATED"
                details = (f"Role={role_map.get(old['role_id'])} -> {editable[values['role_id']]}; "
                    f"active={bool(old['is_active'])} -> {enabled}; password changed={bool(hashed)}")
            cursor.execute("""INSERT INTO audit_logs (actor_user_id,action,entity_type,entity_id,details)
                VALUES (%s,%s,'user',%s,%s)""", (g.user["user_id"],action,target_id,details))
            db.commit()
        except mysql.connector.IntegrityError as exc:
            db.rollback()
            if exc.errno == 1062:
                flash("This email is already registered.", "error")
                return form(values,409)
            raise
        except BaseException:
            db.rollback()
            raise
        finally:
            cursor.close()
        flash("User account saved successfully.", "success")
        return redirect(url_for("users"))
