# Milestone 3 — Ticket assignment and resolution
Requires milestones 1 and 2. Stop Flask before extracting this update. No database migration or dependency installation.

## Workflow
Requester creates Open ticket. Department supervisor reviews priority and assigns an active technician from the ticket's routing department. Technician starts work, then documents resolution. Department supervisor reviews resolution and closes the ticket. Closing ends the active assignment. Supervisor may reassign unresolved work within their department; replacing the technician returns the status to Assigned. Keeping the same technician preserves status and reviews priority. No cross-department escalation or reopening yet.

## Security
Server-side role and object authorization; CSRF; parameterized SQL; transactional ticket/assignment changes and audit/event inserts; ticket row lock serializes mutations. Requester, administrator, and management cannot mutate via the workflow route. Technician can only act on their active assignment. Management remains aggregate-only. No production deployment or real data.

## Local verification checklist (not yet executed)
- Provision media-supervisor@example.invalid and media-tech@example.invalid.
- Supervisor signs in and opens ticket #13. Review priority and assign active technician.
- Technician signs in; start work, document synthetic resolution, mark resolved.
- Supervisor signs in; review resolution, close.
- Requester sees Closed. Technician no longer sees ticket after assignment ends.
- Run testing/04_verify_ticket_workflow.sql in MySQL Workbench; verify five lifecycle events (unless additional reassignment/review events occurred), audit records, resolution and closure timestamps, and ended assignment.
- Verify non-authorized users cannot mutate tickets (403) or access out-of-scope detail (404).
