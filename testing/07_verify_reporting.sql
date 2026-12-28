-- Read-only verification of department report and CSV export audit.
USE church_it_service_management;
SELECT d.department_name, COUNT(t.ticket_id) AS total,
    COALESCE(SUM(t.status IN ('Open','Assigned','In Progress')),0) AS unresolved,
    COALESCE(SUM(t.status IN ('Resolved','Closed')),0) AS completed
FROM departments d LEFT JOIN tickets t ON t.department_id=d.department_id
GROUP BY d.department_id,d.department_name ORDER BY d.department_name;
SELECT l.action,u.full_name AS actor,l.details,l.created_at
FROM audit_logs l LEFT JOIN users u ON u.user_id=l.actor_user_id
WHERE l.action='REPORT_EXPORTED' AND l.entity_type='report'
ORDER BY l.audit_id DESC;
