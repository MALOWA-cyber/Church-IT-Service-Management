-- Read-only checks; use only the demo schema.
USE church_it_service_management;

SELECT COUNT(*) AS total_tickets,
 COALESCE(SUM(status IN ('Open','Assigned','In Progress')),0) AS unresolved,
 COALESCE(SUM(status IN ('Resolved','Closed')),0) AS completed
FROM tickets;

SELECT COUNT(*) AS department_count FROM departments;
SELECT COUNT(*) AS equipment_count FROM assets;
SELECT COUNT(*) AS account_count, COALESCE(SUM(is_active=1),0) AS active_accounts,
 COALESCE(SUM(is_active=0),0) AS disabled_accounts FROM users;

-- Expected zero rows: no more than one active assignment for each ticket.
SELECT ticket_id, COUNT(*) AS active_assignments
FROM ticket_assignments WHERE ended_at IS NULL
GROUP BY ticket_id HAVING COUNT(*) > 1;

-- Expected zero rows: no active assignment on closed tickets.
SELECT t.ticket_id FROM tickets t JOIN ticket_assignments a ON t.ticket_id=a.ticket_id
WHERE t.status='Closed' AND a.ended_at IS NULL;

-- Expected zero rows: no unresolved/closed timestamp inconsistencies.
SELECT ticket_id,status,resolved_at,closed_at FROM tickets
WHERE (status IN ('Resolved','Closed') AND resolved_at IS NULL)
 OR (status='Closed' AND closed_at IS NULL)
 OR (status IN ('Open','Assigned','In Progress') AND resolved_at IS NOT NULL)
 OR (status<>'Closed' AND closed_at IS NOT NULL)
 OR (resolved_at<created_at OR closed_at<resolved_at);
