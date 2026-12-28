# Installation and local demonstration guide

## Prerequisites

- Windows PowerShell, Python 3, MySQL Server 8, MySQL Workbench, Git.
- Tested by the project owner using Python 3.14.4 and MySQL 8.0.46. Dependency versions are recorded in application/requirements.txt.
- A fresh project directory or a trusted copy of the complete final project source. Do not run these initialization steps over production data.

## 1. Prepare MySQL

In MySQL Workbench, connect as an authorized local administrator. Open and execute these scripts in order:
1. database/01_church_database_schema.sql
2. database/02_seed_demo_data.sql
3. database/03_reporting_queries.sql (optional verification)

The schema creates nine tables. The seed contains synthetic accounts disabled by default and twelve sample tickets. Do not rerun seeding over a modified demo if you intend to preserve its exact history.

Create a local MySQL account named church_app for host 127.0.0.1. Choose a unique strong password privately in Workbench. Use the existing saved administrator connection or your own authorized account. Do not put an actual password in a repository SQL script.

With the account created, grant only the needed database permissions using an authorized administrative connection:

```sql
GRANT SELECT ON church_it_service_management.* TO 'church_app'@'127.0.0.1';
GRANT INSERT, UPDATE ON church_it_service_management.users TO 'church_app'@'127.0.0.1';
GRANT INSERT, UPDATE ON church_it_service_management.assets TO 'church_app'@'127.0.0.1';
GRANT INSERT, UPDATE ON church_it_service_management.tickets TO 'church_app'@'127.0.0.1';
GRANT INSERT, UPDATE ON church_it_service_management.ticket_assignments TO 'church_app'@'127.0.0.1';
GRANT INSERT ON church_it_service_management.ticket_events TO 'church_app'@'127.0.0.1';
GRANT INSERT ON church_it_service_management.audit_logs TO 'church_app'@'127.0.0.1';
SHOW GRANTS FOR 'church_app'@'127.0.0.1';
```

No global privileges, database DDL, DELETE, or audit-log UPDATE are needed.

## 2. Prepare Python

From the repository root in PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r .\application\requirements.txt
.\.venv\Scripts\python.exe .\application\setup_local.py
```

When prompted, enter the MySQL church_app password privately. The script tests the connection and creates the local .env. Keep it private. Do not overwrite an existing working environment unless necessary.

## 3. Provision a demo administrator

```powershell
.\.venv\Scripts\python.exe .\application\provision_demo_user.py admin@example.invalid
```

Choose a new application password of at least 16 characters, not the database password.

## 4. Start the server

```powershell
.\.venv\Scripts\python.exe .\application\app.py
```

Keep PowerShell open and visit http://127.0.0.1:5000. Sign in as admin@example.invalid. The final project source already includes the installed modules; do not reinstall older ZIPs. If using milestone packages instead, apply the workflow fix (FOR SHARE for the technician-role join) and install each additive module in order.

## 5. Demonstrate the workflow

In User management, activate the seeded office@example.invalid, media-supervisor@example.invalid, media-tech@example.invalid and manager@example.invalid accounts with distinct locally chosen passwords. The CLI provisioner can also activate existing synthetic accounts.

1. Requester: create a camera issue; confirm Media and Livestreaming routing.
2. Supervisor: assign an active technician and review priority.
3. Technician: start work, document a simulated resolution, mark Resolved.
4. Supervisor: review and close; verify assignment ends.
5. Administrator: register and update a synthetic asset; register and disable a synthetic requester.
6. Church management: view aggregate reports and export department CSV.

Record the actual ticket ID and use it in verification scripts; the original demonstration used ticket 13. A fresh seed starts with 12 tickets, so the first new ticket may be 13. Never rely on a fixed ID if the database has additional records.

## Troubleshooting

- Browser unreachable: confirm the Flask terminal is running and open the exact HTTP loopback address.
- MySQL 1045: check the app account and locally stored password.
- MySQL 1142: check the specific denied operation; do not grant broad privileges. The previously corrected role-eligibility query uses FOR SHARE rather than FOR UPDATE on the read-only role lookup.
- 403 or 404 during unauthorized-access tests: expected when accessing prohibited resources.
- Stop Flask with Ctrl+C. Restart after source updates.

## Clean publication

Do not publish .env, .venv, logs containing private data, database dumps, actual passwords, password-bearing SQL scripts, or private screenshots. A new clone should be configured using local credentials. The app is for localhost demonstration only.
