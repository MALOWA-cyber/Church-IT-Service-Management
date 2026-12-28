-- Church IT Service and Support Management System
-- Developer: MALOWA-cyber
-- MySQL 8.0: nine relational tables, 13 foreign keys.
-- No existing databases or tables are deleted.

CREATE DATABASE IF NOT EXISTS church_it_service_management
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE church_it_service_management;

CREATE TABLE IF NOT EXISTS roles (
    role_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS departments (
    department_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
    user_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    role_id INT NOT NULL,
    department_id INT NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id),
    CONSTRAINT fk_users_department FOREIGN KEY (department_id) REFERENCES departments(department_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ticket_categories (
    category_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS assets (
    asset_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    asset_tag VARCHAR(50) NOT NULL UNIQUE,
    asset_name VARCHAR(120) NOT NULL,
    asset_type VARCHAR(80) NOT NULL,
    location VARCHAR(120) NOT NULL,
    status ENUM('Operational','Maintenance','Retired') NOT NULL DEFAULT 'Operational',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_assets_department FOREIGN KEY (department_id) REFERENCES departments(department_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS tickets (
    ticket_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    requester_id INT NOT NULL,
    department_id INT NOT NULL,
    category_id INT NOT NULL,
    asset_id INT NULL,
    subject VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    priority ENUM('Critical','High','Medium','Low') NOT NULL DEFAULT 'Medium',
    status ENUM('Open','Assigned','In Progress','Resolved','Closed') NOT NULL DEFAULT 'Open',
    resolution_summary TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL,
    closed_at DATETIME NULL,
    KEY ix_tickets_department_status (department_id,status),
    KEY ix_tickets_priority_status (priority,status),
    CONSTRAINT fk_tickets_requester FOREIGN KEY (requester_id) REFERENCES users(user_id),
    CONSTRAINT fk_tickets_department FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CONSTRAINT fk_tickets_category FOREIGN KEY (category_id) REFERENCES ticket_categories(category_id),
    CONSTRAINT fk_tickets_asset FOREIGN KEY (asset_id) REFERENCES assets(asset_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ticket_assignments (
    assignment_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    ticket_id INT NOT NULL,
    assigned_to INT NOT NULL,
    assigned_by INT NOT NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ended_at DATETIME NULL,
    active_ticket_id INT GENERATED ALWAYS AS (
        CASE WHEN ended_at IS NULL THEN ticket_id ELSE NULL END
    ) STORED,
    UNIQUE KEY uq_one_active_assignment (active_ticket_id),
    CONSTRAINT fk_assignments_ticket FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id),
    CONSTRAINT fk_assignments_assignee FOREIGN KEY (assigned_to) REFERENCES users(user_id),
    CONSTRAINT fk_assignments_assigner FOREIGN KEY (assigned_by) REFERENCES users(user_id),
    CONSTRAINT chk_assignment_dates CHECK (ended_at IS NULL OR ended_at >= assigned_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ticket_events (
    event_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    ticket_id INT NOT NULL,
    actor_user_id INT NULL,
    event_type VARCHAR(50) NOT NULL,
    old_status ENUM('Open','Assigned','In Progress','Resolved','Closed') NULL,
    new_status ENUM('Open','Assigned','In Progress','Resolved','Closed') NULL,
    event_note TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY ix_events_ticket_time (ticket_id,created_at),
    CONSTRAINT fk_events_ticket FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id),
    CONSTRAINT fk_events_actor FOREIGN KEY (actor_user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
    audit_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    actor_user_id INT NULL,
    action VARCHAR(80) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id BIGINT NULL,
    details TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY ix_audit_entity (entity_type,entity_id),
    KEY ix_audit_created_at (created_at),
    CONSTRAINT fk_audit_actor FOREIGN KEY (actor_user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

-- Verify the created tables.
SHOW TABLES;

SELECT COUNT(*) AS table_count
FROM information_schema.tables
WHERE table_schema = 'church_it_service_management'
  AND table_type = 'BASE TABLE';

SELECT COUNT(*) AS foreign_key_count
FROM information_schema.key_column_usage
WHERE table_schema = 'church_it_service_management'
  AND referenced_table_name IS NOT NULL;
