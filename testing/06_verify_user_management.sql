-- Read-only verification. Never select password hashes or credential fields.
USE church_it_service_management;
SELECT u.full_name,u.email,r.role_name,d.department_name,u.is_active
FROM users u JOIN roles r ON r.role_id=u.role_id JOIN departments d ON d.department_id=u.department_id
WHERE u.email='demo-hospitality-099@example.invalid';
SELECT l.action,a.full_name AS actor,l.details,l.created_at
FROM audit_logs l JOIN users u ON u.user_id=l.entity_id
LEFT JOIN users a ON a.user_id=l.actor_user_id
WHERE l.entity_type='user' AND u.email='demo-hospitality-099@example.invalid'
ORDER BY l.audit_id;
