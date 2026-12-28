"""Install reporting alongside existing modules, preserving local modifications."""
from pathlib import Path
import ast, tempfile, shutil
root = Path(__file__).resolve().parent
app,base = root/"app.py",root/"templates"/"base.html"
a,b=app.read_text(encoding="utf-8-sig"),base.read_text(encoding="utf-8-sig")
def patch(text, old, new):
    if new in text:
        return text
    if text.count(old)!=1:
        raise SystemExit("Expected application structure not found; no changes made.")
    return text.replace(old,new,1)
a=patch(a,"\n    return app\n","\n    from service_reporting import register_report_routes\n    register_report_routes(app, get_db, rows, login_required)\n\n    return app\n")
nav='    <div class="account">\n'
b=patch(b,nav,nav+'''      {% if g.user.role_name in ["System Administrator","Church Management"] %}
      <a href="{{ url_for('reports') }}" style="color:white;font-weight:650">Service reports</a>
      {% endif %}
''')
ast.parse(a)
ast.parse((root/"service_reporting.py").read_text(encoding="utf-8"))
backup=Path(tempfile.mkdtemp(prefix="church_reporting_backup_"))
shutil.copy2(app,backup/"app.py")
shutil.copy2(base,backup/"base.html")
try:
    app.write_text(a,encoding="utf-8")
    base.write_text(b,encoding="utf-8")
except BaseException:
    shutil.copy2(backup/"app.py",app)
    shutil.copy2(backup/"base.html",base)
    raise
print("SUCCESS: Reporting module installed.")
print("Existing modules preserved.")
print("Rollback copies:",backup)
