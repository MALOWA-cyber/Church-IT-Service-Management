# Milestone 2 — Ticket submission and visibility

Requires the working milestone 1 application and existing seeded MySQL schema.
Stop the Flask server before extracting this update over the project root.
No schema migration, new dependency or change to .env is needed.

## Implemented
- Requesters submit subject, category and description; the application supplies requester ID, routing, Medium priority and Open status.
- Category-to-department routing matches the existing synthetic lookup rows.
- Ticket insert, ticket event and audit log are one transaction.
- CSRF protection, bound SQL values and server-side validation.
- Ticket detail view reuses existing ticket scope: requester-owned, technician-active assignment, supervisor-routing department, administrator-all. Management is aggregate-only.
- Requesters cannot choose a requester identity, initial status or routing department in the form.
- No equipment selection, assignment, escalation, resolution or closure controls yet.

## Local verification checklist (not yet run)
1. Provision office@example.invalid using application/provision_demo_user.py.
2. Sign in as requester, submit a synthetic camera issue. Confirm Open, Medium and Media and Livestreaming.
3. Return to the requester dashboard and verify the newly created ticket appears.
4. Sign in as admin@example.invalid; verify 13 tickets, 9 unresolved and 4 completed if starting from the original 12-ticket dataset.
5. Attempt /tickets/new as administrator; expect 403.
6. As the requester, attempt to view another requester's ticket; expect 404.
7. Verify ticket_events and audit_logs contain the creation record.
8. Keep screenshots synthetic and exclude credentials, .env and personal information.

The prototype does not send notifications or replace direct safety reporting.
