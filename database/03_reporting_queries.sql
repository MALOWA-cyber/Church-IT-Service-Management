-- Church IT Service and Support Management System
-- Developer: MALOWA-cyber
-- Purpose: Read-only operational reporting and relational query practice.
-- Run after 01_church_database_schema.sql and 02_seed_demo_data.sql.

USE church_it_service_management;

-- REPORT 1: Ticket details across multiple related tables.
-- INNER JOIN retrieves required relationships; LEFT JOIN retains tickets
-- that do not yet have an equipment record or active assignment.
SELECT
    t.ticket_id,
    t.subject,
    d.department_name AS support_department,
    c.category_name,
    u.full_name AS requester,
    COALESCE(a.asset_tag, 'Not linked') AS asset_tag,
    COALESCE(tech.full_name, 'Unassigned') AS active_technician,
    t.priority,
    t.status,
    t.created_at
FROM tickets AS t
JOIN departments AS d ON d.department_id = t.department_id
JOIN ticket_categories AS c ON c.category_id = t.category_id
JOIN users AS u ON u.user_id = t.requester_id
LEFT JOIN assets AS a ON a.asset_id = t.asset_id
LEFT JOIN ticket_assignments AS ta
    ON ta.ticket_id = t.ticket_id AND ta.ended_at IS NULL
LEFT JOIN users AS tech ON tech.user_id = ta.assigned_to
ORDER BY t.ticket_id;

-- REPORT 2: Dashboard key performance indicators (KPIs).
-- Resolved and Closed tickets count as completed.
SELECT
    COUNT(*) AS total_tickets,
    SUM(CASE WHEN status IN ('Open', 'Assigned', 'In Progress')
        THEN 1 ELSE 0 END) AS unresolved_tickets,
    SUM(CASE WHEN status IN ('Resolved', 'Closed')
        THEN 1 ELSE 0 END) AS completed_tickets,
    ROUND(
        100.0 * SUM(CASE WHEN status IN ('Resolved', 'Closed')
            THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 1
    ) AS completion_rate_pct,
    ROUND(AVG(CASE WHEN resolved_at IS NOT NULL
        THEN TIMESTAMPDIFF(MINUTE, created_at, resolved_at) / 60.0 END), 2)
        AS avg_resolution_hours
FROM tickets;

-- REPORT 3: Ticket count by status.
SELECT status, COUNT(*) AS ticket_count
FROM tickets
GROUP BY status
ORDER BY FIELD(status, 'Open', 'Assigned', 'In Progress', 'Resolved', 'Closed');

-- REPORT 4: Department workload, including departments with no tickets.
SELECT
    d.department_name,
    COUNT(t.ticket_id) AS total_tickets,
    SUM(CASE WHEN t.status IN ('Open', 'Assigned', 'In Progress')
        THEN 1 ELSE 0 END) AS unresolved_tickets,
    SUM(CASE WHEN t.status IN ('Resolved', 'Closed')
        THEN 1 ELSE 0 END) AS completed_tickets
FROM departments AS d
LEFT JOIN tickets AS t ON t.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY total_tickets DESC, d.department_name;

-- REPORT 5: Unresolved high-priority incidents.
SELECT
    t.ticket_id,
    t.subject,
    d.department_name,
    t.priority,
    t.status,
    t.created_at
FROM tickets AS t
JOIN departments AS d ON d.department_id = t.department_id
WHERE t.priority IN ('Critical', 'High')
  AND t.status IN ('Open', 'Assigned', 'In Progress')
ORDER BY FIELD(t.priority, 'Critical', 'High'), t.created_at;

-- REPORT 6: Equipment inventory by status.
SELECT status, COUNT(*) AS asset_count
FROM assets
GROUP BY status
ORDER BY status;

-- REPORT 7: Technician workload, including technicians with no active assignment.
SELECT
    u.full_name AS technician,
    d.department_name,
    COUNT(ta.assignment_id) AS active_assignments,
    SUM(CASE WHEN t.status IN ('Assigned', 'In Progress')
        THEN 1 ELSE 0 END) AS tickets_in_work
FROM users AS u
JOIN roles AS r ON r.role_id = u.role_id
JOIN departments AS d ON d.department_id = u.department_id
LEFT JOIN ticket_assignments AS ta
    ON ta.assigned_to = u.user_id AND ta.ended_at IS NULL
LEFT JOIN tickets AS t ON t.ticket_id = ta.ticket_id
WHERE r.role_name = 'Technician'
GROUP BY u.user_id, u.full_name, d.department_name
ORDER BY active_assignments DESC, technician;

-- REPORT 8: Complete history of the simulated microphone incident.
SELECT
    t.ticket_id,
    t.subject,
    e.event_type,
    e.old_status,
    e.new_status,
    COALESCE(u.full_name, 'System') AS actor,
    e.created_at AS event_time,
    e.event_note
FROM ticket_events AS e
JOIN tickets AS t ON t.ticket_id = e.ticket_id
LEFT JOIN users AS u ON u.user_id = e.actor_user_id
WHERE t.subject LIKE 'DEMO-004:%'
ORDER BY e.created_at, e.event_id;

-- REPORT 9: Recent audit events.
SELECT
    a.audit_id,
    COALESCE(u.full_name, 'System') AS actor,
    a.action,
    a.entity_type,
    a.entity_id,
    a.created_at
FROM audit_logs AS a
LEFT JOIN users AS u ON u.user_id = a.actor_user_id
ORDER BY a.created_at DESC, a.audit_id DESC
LIMIT 20;

-- REPORT 10: Verify database relationships.
SELECT table_name, constraint_name, referenced_table_name
FROM information_schema.key_column_usage
WHERE table_schema = 'church_it_service_management'
  AND referenced_table_name IS NOT NULL
ORDER BY table_name, constraint_name;
