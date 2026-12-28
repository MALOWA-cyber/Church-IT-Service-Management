-- Church IT Service and Support Management System
-- Author: MALOWA-cyber
-- Synthetic demonstration records only. No real people, credentials or equipment.
-- Demo user accounts are disabled until locally provisioned. The password hashes
-- correspond to random discarded values; no usable password is included.
-- Run after 01_church_database_schema.sql. Non-destructive; existing matching
-- lookup rows and demo records are retained on re-execution.
USE church_it_service_management;
START TRANSACTION;

-- roles
INSERT INTO roles (role_name)
SELECT 'Requester'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN roles existing ON role_name = 'Requester'
WHERE existing.role_id IS NULL;

INSERT INTO roles (role_name)
SELECT 'Technician'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN roles existing ON role_name = 'Technician'
WHERE existing.role_id IS NULL;

INSERT INTO roles (role_name)
SELECT 'Department Supervisor'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN roles existing ON role_name = 'Department Supervisor'
WHERE existing.role_id IS NULL;

INSERT INTO roles (role_name)
SELECT 'System Administrator'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN roles existing ON role_name = 'System Administrator'
WHERE existing.role_id IS NULL;

INSERT INTO roles (role_name)
SELECT 'Church Management'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN roles existing ON role_name = 'Church Management'
WHERE existing.role_id IS NULL;

-- departments
INSERT INTO departments (department_name)
SELECT 'Church Administration'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Church Administration'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'IT Department'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'IT Department'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Media and Livestreaming'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Media and Livestreaming'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Sound and Audio-Visual'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Sound and Audio-Visual'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Finance'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Finance'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Children''s Ministry'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Children''s Ministry'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Hospitality'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Hospitality'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Pastoral Office'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Pastoral Office'
WHERE existing.department_id IS NULL;

INSERT INTO departments (department_name)
SELECT 'Security'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN departments existing ON department_name = 'Security'
WHERE existing.department_id IS NULL;

-- ticket_categories
INSERT INTO ticket_categories (category_name)
SELECT 'Computer Hardware'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Computer Hardware'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Computer Software'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Computer Software'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Network and Internet'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Network and Internet'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Camera and Livestreaming'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Camera and Livestreaming'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Microphone and Audio Equipment'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Microphone and Audio Equipment'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Auditorium Lighting'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Auditorium Lighting'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Parking Lot Lighting'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Parking Lot Lighting'
WHERE existing.category_id IS NULL;

INSERT INTO ticket_categories (category_name)
SELECT 'Other Technical Issues'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_categories existing ON category_name = 'Other Technical Issues'
WHERE existing.category_id IS NULL;

-- Synthetic disabled user accounts
INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'System Administrator'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), 'admin@example.invalid', 'Demo Administrator', 'pbkdf2:sha256:600000$9ace1a2ada90a501$47304bb26d207dfe853dcfdcb6fad4a1ddfc630a4bcebb8f0b0be762053b6ff2', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'admin@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Church Management'), (SELECT department_id FROM departments WHERE department_name = 'Pastoral Office'), 'manager@example.invalid', 'Demo Church Manager', 'pbkdf2:sha256:600000$b2bf11eba249e134$a06eb9fb905593e9123c6113bfc808be29664d0a652aac4e63e8614d5983457c', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'manager@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Requester'), (SELECT department_id FROM departments WHERE department_name = 'Church Administration'), 'office@example.invalid', 'Demo Office Requester', 'pbkdf2:sha256:600000$99fbf2a614206cad$cbf358d56c10bd56570c016244a90a33ff4767266d6a9938096d56bf1735f5ef', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'office@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Requester'), (SELECT department_id FROM departments WHERE department_name = 'Finance'), 'finance@example.invalid', 'Demo Finance Requester', 'pbkdf2:sha256:600000$a0bf2cae4870239e$21aef5ffda4b64b5fc3c1239a373ad8cfd1e8bf985b912884da57ed8ae26d811', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'finance@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Requester'), (SELECT department_id FROM departments WHERE department_name = 'Children''s Ministry'), 'children@example.invalid', 'Demo Children Ministry Requester', 'pbkdf2:sha256:600000$382180c3e990a1aa$aa7059624d572654d9fd259cfea2c9efd57c099d3fd923bfbafc7157f9cc92b7', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'children@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Requester'), (SELECT department_id FROM departments WHERE department_name = 'Hospitality'), 'hospitality@example.invalid', 'Demo Hospitality Requester', 'pbkdf2:sha256:600000$84357861f418b081$b4d402282fea6fa8343c7b70b7757b2fdb1bb9d1cc46ab34bcf055bc799d1e3b', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'hospitality@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Requester'), (SELECT department_id FROM departments WHERE department_name = 'Pastoral Office'), 'pastoral@example.invalid', 'Demo Pastoral Requester', 'pbkdf2:sha256:600000$a6ccef1752b8c7ea$e9c593901e034178bbfb2b27c16b497b6e194350a12e54eb269a6b29b2704fe7', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'pastoral@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Requester'), (SELECT department_id FROM departments WHERE department_name = 'Security'), 'security-requester@example.invalid', 'Demo Security Requester', 'pbkdf2:sha256:600000$c77b575ec529dd7c$a3521d4545a9c44a3cc482096a74fbefbe53c98c56a2495a9563ceb906341163', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'security-requester@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Technician'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), 'it-tech@example.invalid', 'Demo IT Technician', 'pbkdf2:sha256:600000$d561ca5abc1dbf7d$4d51d3db2feb75dfa35c621670072ea55e3206c00469ca824ce6af324ed771d8', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'it-tech@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Technician'), (SELECT department_id FROM departments WHERE department_name = 'Media and Livestreaming'), 'media-tech@example.invalid', 'Demo Media Technician', 'pbkdf2:sha256:600000$d6b25664503a8bcd$4151dbcd45dfada3036d8845837f17cba4d690acfbd1238692ec1b4a70cd5016', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'media-tech@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Technician'), (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), 'av-tech@example.invalid', 'Demo AV Technician', 'pbkdf2:sha256:600000$a56684a6ce64befb$842c62ca82dfddb0dd9276f000143da020becd69d61901bf441a5c81b1d36e5b', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'av-tech@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Technician'), (SELECT department_id FROM departments WHERE department_name = 'Security'), 'security-tech@example.invalid', 'Demo Security Support Technician', 'pbkdf2:sha256:600000$5ce7bd3bfb137123$87c402bc053b9b23c75a9c657979d04aa85a5c84d99170acadc6c1ea2ad1684b', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'security-tech@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Department Supervisor'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), 'it-supervisor@example.invalid', 'Demo IT Supervisor', 'pbkdf2:sha256:600000$95ead5a65ad09393$60b5de09edb51aa023f477752de127b274a850f7db0eefd801eab74340820fd3', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'it-supervisor@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Department Supervisor'), (SELECT department_id FROM departments WHERE department_name = 'Media and Livestreaming'), 'media-supervisor@example.invalid', 'Demo Media Supervisor', 'pbkdf2:sha256:600000$3156baa950b1dea8$6b2829dab02e9bca9c23de056058523e25cfec840ceba4aefbe97bf3bde76c9c', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'media-supervisor@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Department Supervisor'), (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), 'av-supervisor@example.invalid', 'Demo AV Supervisor', 'pbkdf2:sha256:600000$69eef2a8de688cd0$f67f988cd27c0d0c0f8762676a5417559c0b307962463a95e8fa8e430ef1313c', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'av-supervisor@example.invalid'
WHERE existing.user_id IS NULL;

INSERT INTO users (role_id, department_id, email, full_name, password_hash, is_active)
SELECT (SELECT role_id FROM roles WHERE role_name = 'Department Supervisor'), (SELECT department_id FROM departments WHERE department_name = 'Security'), 'security-supervisor@example.invalid', 'Demo Security Supervisor', 'pbkdf2:sha256:600000$d067d9f59121b77c$43085f31b3eb0f67741cabf31a50ac0c8f0c6ecccaeb44e84e24a0bbda849096', FALSE
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN users existing ON email = 'security-supervisor@example.invalid'
WHERE existing.user_id IS NULL;

-- Synthetic equipment inventory
INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Church Administration'), 'DEMO-PC-001', 'Office desktop', 'Computer', 'Demo office', 'Operational'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-PC-001'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Finance'), 'DEMO-PC-002', 'Finance workstation', 'Computer', 'Demo finance office', 'Maintenance'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-PC-002'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Media and Livestreaming'), 'DEMO-CAM-001', 'Livestream camera', 'Camera', 'Demo media booth', 'Maintenance'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-CAM-001'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), 'DEMO-MIC-001', 'Wireless microphone', 'Audio', 'Demo auditorium', 'Operational'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-MIC-001'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), 'DEMO-LGT-001', 'Auditorium lighting controller', 'Lighting', 'Demo auditorium', 'Maintenance'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-LGT-001'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Security'), 'DEMO-LGT-002', 'Parking lot lighting fixture', 'Lighting', 'Demo exterior area', 'Maintenance'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-LGT-002'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'IT Department'), 'DEMO-NET-001', 'Wireless access point', 'Network', 'Demo network closet', 'Operational'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-NET-001'
WHERE existing.asset_id IS NULL;

INSERT INTO assets (department_id, asset_tag, asset_name, asset_type, location, status)
SELECT (SELECT department_id FROM departments WHERE department_name = 'Children''s Ministry'), 'DEMO-PC-003', 'Ministry check-in computer', 'Computer', 'Demo check-in area', 'Operational'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN assets existing ON asset_tag = 'DEMO-PC-003'
WHERE existing.asset_id IS NULL;

-- DEMO-001: Desktop not booting
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'office@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Computer Hardware'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-PC-001'), 'DEMO-001: Desktop not booting', 'The demo office desktop fails to boot.', 'High', 'Open', NULL, '2026-12-11 09:00:00', '2026-12-11 09:00:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-001: Desktop not booting' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-001: Desktop not booting' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'office@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-001 synthetic history: CREATED', '2026-12-11 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-001: Desktop not booting' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-001 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

-- DEMO-002: Spreadsheet application freezes
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'finance@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Computer Software'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-PC-002'), 'DEMO-002: Spreadsheet application freezes', 'Finance demo spreadsheet software stops responding.', 'Medium', 'In Progress', NULL, '2026-12-12 09:00:00', '2026-12-12 10:00:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), '2026-12-12 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'finance@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-002 synthetic history: CREATED', '2026-12-12 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')) AND event_note = 'DEMO-002 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-002 synthetic history: ASSIGNED', '2026-12-12 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')) AND event_note = 'DEMO-002 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-002 synthetic history: WORK_STARTED', '2026-12-12 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-002: Spreadsheet application freezes' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')) AND event_note = 'DEMO-002 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

-- DEMO-003: Livestream camera feed unavailable
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'Media and Livestreaming'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Camera and Livestreaming'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-CAM-001'), 'DEMO-003: Livestream camera feed unavailable', 'A demo camera feed is not displayed on the media workstation.', 'High', 'Assigned', NULL, '2026-12-13 09:00:00', '2026-12-13 09:30:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'media-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'media-supervisor@example.invalid'), '2026-12-13 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-003 synthetic history: CREATED', '2026-12-13 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-003 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'media-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-003 synthetic history: ASSIGNED', '2026-12-13 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-003: Livestream camera feed unavailable' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-003 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

-- DEMO-004: Microphone audio interruption
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Microphone and Audio Equipment'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-MIC-001'), 'DEMO-004: Microphone audio interruption', 'The demonstration microphone intermittently loses audio.', 'Critical', 'Resolved', 'Demo resolution recorded after authorized support review; no actual work was performed.', '2026-12-14 09:00:00', '2026-12-14 12:00:00', '2026-12-14 12:00:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'av-supervisor@example.invalid'), '2026-12-14 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-004 synthetic history: CREATED', '2026-12-14 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-004 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-004 synthetic history: ASSIGNED', '2026-12-14 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-004 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-004 synthetic history: WORK_STARTED', '2026-12-14 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-004 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-tech@example.invalid'), 'RESOLVED', 'In Progress', 'Resolved', 'DEMO-004 synthetic history: RESOLVED', '2026-12-14 12:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-004: Microphone audio interruption' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-004 synthetic history: RESOLVED'
WHERE existing.event_id IS NULL;

-- DEMO-005: Auditorium lighting issue
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'office@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Auditorium Lighting'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-LGT-001'), 'DEMO-005: Auditorium lighting issue', 'A simulated auditorium lighting fault was reported for authorized facilities follow-up.', 'High', 'In Progress', NULL, '2026-12-15 09:00:00', '2026-12-15 10:00:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'av-supervisor@example.invalid'), '2026-12-15 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'office@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-005 synthetic history: CREATED', '2026-12-15 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-005 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-005 synthetic history: ASSIGNED', '2026-12-15 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-005 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'av-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-005 synthetic history: WORK_STARTED', '2026-12-15 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-005: Auditorium lighting issue' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-005 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

-- DEMO-006: Parking lot lighting outage
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'security-requester@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'Security'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Parking Lot Lighting'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-LGT-002'), 'DEMO-006: Parking lot lighting outage', 'A simulated outdoor lighting issue was reported for authorized facilities follow-up.', 'High', 'Open', NULL, '2026-12-16 09:00:00', '2026-12-16 09:00:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-006: Parking lot lighting outage' AND requester_id = (SELECT user_id FROM users WHERE email = 'security-requester@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-006: Parking lot lighting outage' AND requester_id = (SELECT user_id FROM users WHERE email = 'security-requester@example.invalid')), (SELECT user_id FROM users WHERE email = 'security-requester@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-006 synthetic history: CREATED', '2026-12-16 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-006: Parking lot lighting outage' AND requester_id = (SELECT user_id FROM users WHERE email = 'security-requester@example.invalid')) AND event_note = 'DEMO-006 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

-- DEMO-007: Check-in computer display problem
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'children@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Computer Hardware'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-PC-003'), 'DEMO-007: Check-in computer display problem', 'The demonstration check-in workstation display is blank.', 'Medium', 'Assigned', NULL, '2026-12-17 09:00:00', '2026-12-17 09:30:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), '2026-12-17 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')), (SELECT user_id FROM users WHERE email = 'children@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-007 synthetic history: CREATED', '2026-12-17 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')) AND event_note = 'DEMO-007 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-007 synthetic history: ASSIGNED', '2026-12-17 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-007: Check-in computer display problem' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')) AND event_note = 'DEMO-007 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

-- DEMO-008: Intermittent Wi-Fi connectivity
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'office@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Network and Internet'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-NET-001'), 'DEMO-008: Intermittent Wi-Fi connectivity', 'The simulated office Wi-Fi connection is intermittent.', 'Medium', 'Closed', 'Demo resolution recorded after authorized support review; no actual work was performed.', '2026-12-18 09:00:00', '2026-12-18 13:00:00', '2026-12-18 12:00:00', '2026-12-18 13:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), '2026-12-18 09:30:00', '2026-12-18 13:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'office@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-008 synthetic history: CREATED', '2026-12-18 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-008 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-008 synthetic history: ASSIGNED', '2026-12-18 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-008 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-008 synthetic history: WORK_STARTED', '2026-12-18 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-008 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), 'RESOLVED', 'In Progress', 'Resolved', 'DEMO-008 synthetic history: RESOLVED', '2026-12-18 12:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-008 synthetic history: RESOLVED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'CLOSED', 'Resolved', 'Closed', 'DEMO-008 synthetic history: CLOSED', '2026-12-18 13:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-008: Intermittent Wi-Fi connectivity' AND requester_id = (SELECT user_id FROM users WHERE email = 'office@example.invalid')) AND event_note = 'DEMO-008 synthetic history: CLOSED'
WHERE existing.event_id IS NULL;

-- DEMO-009: Routine software installation
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Computer Software'), NULL, 'DEMO-009: Routine software installation', 'A demo request to install approved office software.', 'Low', 'Closed', 'Demo resolution recorded after authorized support review; no actual work was performed.', '2026-12-19 09:00:00', '2026-12-19 13:00:00', '2026-12-19 12:00:00', '2026-12-19 13:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), '2026-12-19 09:30:00', '2026-12-19 13:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-009 synthetic history: CREATED', '2026-12-19 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-009 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-009 synthetic history: ASSIGNED', '2026-12-19 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-009 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-009 synthetic history: WORK_STARTED', '2026-12-19 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-009 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), 'RESOLVED', 'In Progress', 'Resolved', 'DEMO-009 synthetic history: RESOLVED', '2026-12-19 12:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-009 synthetic history: RESOLVED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'CLOSED', 'Resolved', 'Closed', 'DEMO-009 synthetic history: CLOSED', '2026-12-19 13:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-009: Routine software installation' AND requester_id = (SELECT user_id FROM users WHERE email = 'hospitality@example.invalid')) AND event_note = 'DEMO-009 synthetic history: CLOSED'
WHERE existing.event_id IS NULL;

-- DEMO-010: Camera image quality degraded
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'Media and Livestreaming'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Camera and Livestreaming'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-CAM-001'), 'DEMO-010: Camera image quality degraded', 'The demo livestream image appears blurry.', 'Medium', 'Resolved', 'Demo resolution recorded after authorized support review; no actual work was performed.', '2026-12-20 09:00:00', '2026-12-20 12:00:00', '2026-12-20 12:00:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'media-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'media-supervisor@example.invalid'), '2026-12-20 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-010 synthetic history: CREATED', '2026-12-20 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-010 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'media-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-010 synthetic history: ASSIGNED', '2026-12-20 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-010 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'media-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-010 synthetic history: WORK_STARTED', '2026-12-20 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-010 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')), (SELECT user_id FROM users WHERE email = 'media-tech@example.invalid'), 'RESOLVED', 'In Progress', 'Resolved', 'DEMO-010 synthetic history: RESOLVED', '2026-12-20 12:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-010: Camera image quality degraded' AND requester_id = (SELECT user_id FROM users WHERE email = 'pastoral@example.invalid')) AND event_note = 'DEMO-010 synthetic history: RESOLVED'
WHERE existing.event_id IS NULL;

-- DEMO-011: Network connection slow
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'finance@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'IT Department'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Network and Internet'), (SELECT asset_id FROM assets WHERE asset_tag = 'DEMO-NET-001'), 'DEMO-011: Network connection slow', 'The simulated finance workstation reports slow network access.', 'Medium', 'In Progress', NULL, '2026-12-21 09:00:00', '2026-12-21 10:00:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_assignments (ticket_id, assigned_to, assigned_by, assigned_at, ended_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), '2026-12-21 09:30:00', NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_assignments existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid'))
WHERE existing.assignment_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'finance@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-011 synthetic history: CREATED', '2026-12-21 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')) AND event_note = 'DEMO-011 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-supervisor@example.invalid'), 'ASSIGNED', 'Open', 'Assigned', 'DEMO-011 synthetic history: ASSIGNED', '2026-12-21 09:30:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')) AND event_note = 'DEMO-011 synthetic history: ASSIGNED'
WHERE existing.event_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')), (SELECT user_id FROM users WHERE email = 'it-tech@example.invalid'), 'WORK_STARTED', 'Assigned', 'In Progress', 'DEMO-011 synthetic history: WORK_STARTED', '2026-12-21 10:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-011: Network connection slow' AND requester_id = (SELECT user_id FROM users WHERE email = 'finance@example.invalid')) AND event_note = 'DEMO-011 synthetic history: WORK_STARTED'
WHERE existing.event_id IS NULL;

-- DEMO-012: Audio equipment support request
INSERT INTO tickets (requester_id, department_id, category_id, asset_id, subject, description, priority, status, resolution_summary, created_at, updated_at, resolved_at, closed_at)
SELECT (SELECT user_id FROM users WHERE email = 'children@example.invalid'), (SELECT department_id FROM departments WHERE department_name = 'Sound and Audio-Visual'), (SELECT category_id FROM ticket_categories WHERE category_name = 'Microphone and Audio Equipment'), NULL, 'DEMO-012: Audio equipment support request', 'A demo request to inspect audio equipment before an event.', 'Low', 'Open', NULL, '2026-12-22 09:00:00', '2026-12-22 09:00:00', NULL, NULL
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN tickets existing ON subject = 'DEMO-012: Audio equipment support request' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')
WHERE existing.ticket_id IS NULL;

INSERT INTO ticket_events (ticket_id, actor_user_id, event_type, old_status, new_status, event_note, created_at)
SELECT (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-012: Audio equipment support request' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')), (SELECT user_id FROM users WHERE email = 'children@example.invalid'), 'CREATED', NULL, 'Open', 'DEMO-012 synthetic history: CREATED', '2026-12-22 09:00:00'
FROM (SELECT 1 AS seed_row) seed
LEFT JOIN ticket_events existing ON ticket_id = (SELECT ticket_id FROM tickets WHERE subject = 'DEMO-012: Audio equipment support request' AND requester_id = (SELECT user_id FROM users WHERE email = 'children@example.invalid')) AND event_note = 'DEMO-012 synthetic history: CREATED'
WHERE existing.event_id IS NULL;

-- Generate audit records from the synthetic ticket event history.
INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, details, created_at)
SELECT e.actor_user_id, e.event_type, 'ticket', e.ticket_id, e.event_note, e.created_at
FROM ticket_events e
JOIN tickets t ON t.ticket_id = e.ticket_id
LEFT JOIN audit_logs a ON a.entity_type = 'ticket'
  AND a.entity_id = e.ticket_id AND a.action = e.event_type AND a.details = e.event_note
WHERE t.subject LIKE 'DEMO-%' AND e.event_note LIKE 'DEMO-% synthetic history:%' AND a.audit_id IS NULL;

COMMIT;

-- Verify demo data counts (fresh project expected: 5, 9, 8, 16, 8, 12, 9, 34, 34).
SELECT 'roles' AS table_name, COUNT(*) AS row_count FROM roles
UNION ALL SELECT 'departments', COUNT(*) FROM departments
UNION ALL SELECT 'ticket_categories', COUNT(*) FROM ticket_categories
UNION ALL SELECT 'users (demo)', COUNT(*) FROM users WHERE email LIKE '%@example.invalid'
UNION ALL SELECT 'assets (demo)', COUNT(*) FROM assets WHERE asset_tag LIKE 'DEMO-%'
UNION ALL SELECT 'tickets (demo)', COUNT(*) FROM tickets WHERE subject LIKE 'DEMO-%'
UNION ALL SELECT 'ticket_assignments (demo)', COUNT(*) FROM ticket_assignments a JOIN tickets t ON t.ticket_id = a.ticket_id WHERE t.subject LIKE 'DEMO-%'
UNION ALL SELECT 'ticket_events (demo)', COUNT(*) FROM ticket_events WHERE event_note LIKE 'DEMO-% synthetic history:%'
UNION ALL SELECT 'audit_logs (demo)', COUNT(*) FROM audit_logs WHERE details LIKE 'DEMO-% synthetic history:%';

-- Show the distribution across the five ticket stages.
SELECT status, COUNT(*) AS ticket_count FROM tickets WHERE subject LIKE 'DEMO-%' GROUP BY status;
