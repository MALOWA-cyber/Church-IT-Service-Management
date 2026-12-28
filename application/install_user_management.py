"""Register the user module and bind sessions to the current password hash."""
from pathlib import Path
import ast, tempfile, shutil
root = Path(__file__).resolve().parent
app = root / "app.py"
base = root / "templates" / "base.html"
a = app.read_text(encoding="utf-8-sig")
b = base.read_text(encoding="utf-8-sig")
def patch(text, old, new):
    if new in text:
        return text
    if text.count(old) != 1:
        raise SystemExit("Expected application structure not found; no changes made.")
    return text.replace(old,new,1)
a = patch(a, "from datetime import timedelta", "from datetime import timedelta\nimport hashlib")
a = patch(a, "SELECT u.user_id, u.full_name, u.email, u.department_id,", "SELECT u.user_id, u.full_name, u.email, u.department_id, u.password_hash,")
a = patch(a, 'if result and result[0]["role_name"] in ROLE_SCOPE:', 'if (result and result[0]["role_name"] in ROLE_SCOPE\n                    and session.get("auth_version") == hashlib.sha256(result[0]["password_hash"].encode()).hexdigest()):')
a = patch(a, 'g.user = result[0]', 'g.user = result[0]\n                g.user.pop("password_hash", None)')
a = patch(a, 'session["user_id"] = user["user_id"]', 'session["user_id"] = user["user_id"]\n                session["auth_version"] = hashlib.sha256(user["password_hash"].encode()).hexdigest()')
a = patch(a, "\n    return app\n", "\n    from user_management import register_user_routes\n    register_user_routes(app, get_db, rows, login_required)\n\n    return app\n")
nav = '    <div class="account">\n'
b = patch(b, nav, nav + '''      {% if g.user.role_name == "System Administrator" %}
      <a href="{{ url_for('users') }}" style="color:white;font-weight:650">User management</a>
      {% endif %}
''')
ast.parse(a)
ast.parse((root/"user_management.py").read_text(encoding="utf-8"))
backup = Path(tempfile.mkdtemp(prefix="church_users_backup_"))
shutil.copy2(app,backup/"app.py")
shutil.copy2(base,backup/"base.html")
try:
    app.write_text(a,encoding="utf-8")
    base.write_text(b,encoding="utf-8")
except BaseException:
    shutil.copy2(backup/"app.py",app)
    shutil.copy2(backup/"base.html",base)
    raise
print("SUCCESS: User management module installed.")
print("Existing modules preserved; sign in again after restarting.")
print("Rollback copies:",backup)
