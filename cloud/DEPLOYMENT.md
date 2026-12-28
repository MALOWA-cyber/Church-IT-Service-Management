# Railway public portfolio demonstration

This update preserves the local authenticated application as the default. The online version is deliberately read-only: visitors choose one of five fictional roles, browse the applicable dashboards, lists and ticket details, and export aggregate CSV as manager or administrator. No actual user can authenticate using the public role selector; the roles identify fixed synthetic rows. All modification endpoints are blocked in demo mode and the database account has only read permissions. Public exports are not recorded in the database audit log. The local version retains normal authentication, writes and audit logging.

## Install and test locally first

Apply this package to the project root (not the application folder). Back up your work and check Git status before overwriting the listed files. Use `git diff` before committing. Do not copy any `.env` file and do not stage private files. In the existing Windows project root run:

```powershell
.\.venv\Scripts\python.exe .\cloud\test_public_demo.py
```

This is a mocked database route test suite, not a MySQL integration test. Start the regular local app as usual and verify its original sign-in and workflows before deployment.

## Cloud deployment overview (after local tests)

1. Create a separate Railway MySQL service within the existing project. Keep its database endpoint private. Do not import your local database backup. Only run the committed synthetic schema and seed scripts (01 and 02) against the new cloud service. The scripts use `church_it_service_management` as the database name. Use an authenticated Railway SSH tunnel or another approved private connection for initial setup. Do not expose MySQL to the public internet as a permanent endpoint. Use a fresh cloud database only.
2. Run `cloud/01_create_demo_reader.sql` as the cloud database administrator, once. Copy the generated password directly to Railway variables; never save it to Git or show it in screenshots. Verify SELECT-only grants. The demo app intentionally cannot read `users.password_hash` or the audit log. Do not give the app administrator credentials.
3. Connect the GitHub repository as a separate Railway application service. The root Dockerfile uses a non-root Gunicorn process, Python 3.14 and Railway's PORT. Keep public app networking disabled until tests pass. Railway should build from repository root.
4. Configure private app variables (assuming the database service is named `MySQL`; change reference if named differently):

```
APP_MODE=public_demo
DB_HOST=${{MySQL.MYSQLHOST}}
DB_PORT=${{MySQL.MYSQLPORT}}
DB_NAME=church_it_service_management
DB_USER=church_demo_reader
DB_PASSWORD=<generated read-only account password>
SECRET_KEY=<independent strong random secret, at least 32 characters>
```

Set a `/health` HTTP health check. When healthy, generate a public HTTPS domain for the web app only. Test all five demo roles, CSV export and denied mutation routes before adding the link to your README. Verify no real organizational data, local passwords, or personally identifying information is included. Do not assume a successful build is a production security assessment.

The seed intentionally contains 12 synthetic tickets and eight assets (not the additional locally created records). The local version remains the complete editable prototype. Cloud usage credits may be exhausted, and idle services may sleep. Keep the plan free unless you explicitly choose otherwise.
