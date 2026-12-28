-- Read-only verification; synthetic demonstration equipment.
USE church_it_service_management;
SELECT a.asset_tag, a.asset_name, a.asset_type, d.department_name, a.location, a.status
FROM assets a JOIN departments d ON d.department_id = a.department_id
WHERE a.asset_tag = 'DEMO-CAM-099';
SELECT l.action, u.full_name AS actor, l.details, l.created_at
FROM audit_logs l JOIN assets a ON l.entity_id = a.asset_id
LEFT JOIN users u ON u.user_id = l.actor_user_id
WHERE l.entity_type = 'asset' AND a.asset_tag = 'DEMO-CAM-099'
ORDER BY l.audit_id;
