# Milestone 1: Authentication and reporting dashboard

Run from the project root after executing the schema and seed scripts, creating
the restricted MySQL application account, and running setup_local.py.

1. Provision the disabled synthetic administrator:
   .\.venv\Scripts\python.exe .\application\provision_demo_user.py admin@example.invalid
2. Choose a new unique application password when prompted. It is not the database password.
3. Start the server:
   .\.venv\Scripts\python.exe .\application\app.py
4. Open http://127.0.0.1:5000 and sign in as admin@example.invalid.

Implemented: password hashing, CSRF protection, session authentication, role-scoped
read-only reporting, ticket metrics, status distribution, login/logout audit events.
Requesters see only their own tickets; technicians see their active assignments;
supervisors see their routing department; administrators see all; management sees
aggregate reporting only.

Not implemented yet: ticket mutations, assignment workflow, equipment/user management
UI, CSV export, login throttling, full security testing, production HTTPS/deployment.
The local demo should never be exposed to a public network. Keep .env private.
