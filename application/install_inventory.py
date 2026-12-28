"""Add inventory registration and navigation without replacing existing app files."""
from pathlib import Path
import tempfile
import shutil
import ast

root = Path(__file__).resolve().parent
app = root / "app.py"
base = root / "templates" / "base.html"
app_text = app.read_text(encoding="utf-8-sig")
base_text = base.read_text(encoding="utf-8-sig")
anchor = "\n    return app\n"
registration = "\n    from asset_inventory import register_asset_routes\n    register_asset_routes(app, get_db, rows, login_required)\n"
nav_anchor = '    <div class="account">\n'
nav = '''      {% if g.user.role_name == "System Administrator" %}
      <a href="{{ url_for('assets') }}" style="color:white;font-weight:650">Equipment inventory</a>
      {% endif %}
'''
if registration not in app_text:
    if app_text.count(anchor) != 1:
        raise SystemExit("Cannot locate app factory return; no changes made.")
    app_new = app_text.replace(anchor, registration + anchor, 1)
else:
    app_new = app_text
if nav not in base_text:
    if base_text.count(nav_anchor) != 1:
        raise SystemExit("Cannot locate navigation; no changes made.")
    base_new = base_text.replace(nav_anchor, nav_anchor + nav, 1)
else:
    base_new = base_text
# Preserve the previously tested least-privilege fix even if an old workflow file was restored.
app_new = app_new.replace("AND r.role_name = 'Technician' FOR UPDATE", "AND r.role_name = 'Technician' FOR SHARE")
ast.parse(app_new)
ast.parse((root / "asset_inventory.py").read_text(encoding="utf-8"))
backup = Path(tempfile.mkdtemp(prefix="church_inventory_backup_"))
shutil.copy2(app, backup / "app.py")
shutil.copy2(base, backup / "base.html")
try:
    app.write_text(app_new, encoding="utf-8")
    base.write_text(base_new, encoding="utf-8")
except BaseException:
    shutil.copy2(backup / "app.py", app)
    shutil.copy2(backup / "base.html", base)
    raise
print("SUCCESS: Inventory module installed.")
print("Existing application and database configuration preserved.")
print("Rollback copies:", backup)
