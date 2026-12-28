-- Run ONLY against the separate Railway synthetic database, after schema + seed.
-- The following statement returns a generated password. Save it privately in Railway.
-- Never screenshot or commit the returned secret. Run once; do not run on local DB.
CREATE USER 'church_demo_reader'@'%' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT (user_id, role_id, department_id, email, full_name, is_active)
    ON church_it_service_management.users TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.roles TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.departments TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.ticket_categories TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.assets TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.tickets TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.ticket_assignments TO 'church_demo_reader'@'%';
GRANT SELECT ON church_it_service_management.ticket_events TO 'church_demo_reader'@'%';
SHOW GRANTS FOR 'church_demo_reader'@'%';
