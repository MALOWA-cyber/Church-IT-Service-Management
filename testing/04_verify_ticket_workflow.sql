-- Read-only verification of the synthetic ticket lifecycle.
USE church_it_service_management;
SET @ticket_id = 13;

SELECT t.ticket_id, t.subject, d.department_name, t.priority, t.status,
       t.resolved_at, t.closed_at
FROM tickets t JOIN departments d ON d.department_id = t.department_id
WHERE t.ticket_id = @ticket_id;

SELECT e.event_type, e.old_status, e.new_status, u.full_name AS actor, e.created_at
FROM ticket_events e LEFT JOIN users u ON u.user_id = e.actor_user_id
WHERE e.ticket_id = @ticket_id ORDER BY e.created_at, e.event_id;

SELECT a.action, u.full_name AS actor, a.created_at
FROM audit_logs a LEFT JOIN users u ON u.user_id = a.actor_user_id
WHERE a.entity_type = 'ticket' AND a.entity_id = @ticket_id
ORDER BY a.created_at, a.audit_id;

SELECT u.full_name AS technician, a.assigned_at, a.ended_at
FROM ticket_assignments a JOIN users u ON u.user_id = a.assigned_to
WHERE a.ticket_id = @ticket_id ORDER BY a.assignment_id;
