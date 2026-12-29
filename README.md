# Church IT Service and Support Management System

Independent, local educational portfolio prototype by MALOWA-cyber. This project is not an officially commissioned or deployed church system. All demonstration identities, equipment, requests and performance measurements are synthetic.

## Business problem

Verbal reporting of IT and audiovisual issues can make it difficult to track ownership, priorities, status and resolution history. This prototype models a move to centralized ticketing, equipment registration, role-based access and operational reporting.

## Demonstrated functionality

- Requesters submit ticket subjects, categories and descriptions; routing is automatic.
- Department supervisors prioritize and assign tickets, then review and close resolutions.
- Technicians start and resolve their active assignments.
- Administrators register and edit equipment and synthetic user accounts.
- Church management views aggregate operational dashboards and exports department metrics as CSV.
- MySQL records ticket history and audit events for ticket, asset, account and report-export activities.

## Architecture and technology

Python 3, Flask, Flask-WTF, Werkzeug, Jinja templates, HTML/CSS, MySQL 8 and Git. The local browser communicates with a Flask application bound to loopback; a database access layer uses parameterized SQL against nine relational tables. Password hashes, local environment variables, session checks and role/object-level authorization are used. The existing MySQL application account has limited privileges.

```mermaid
flowchart LR
    A["Local browser"] --> B["Flask routes and forms"]
    B --> C["Authentication and role checks"]
    C --> D["Ticket, inventory, account and reporting services"]
    D --> E["MySQL connector"]
    E --> F[("MySQL database")]
    D --> G["Aggregate CSV export"]
```

## Ticket workflow

```mermaid
flowchart LR
    A["Open"] --> B["Assigned"] --> C["In Progress"] --> D["Resolved"] --> E["Closed"]
```

A supervisor may reassign an unresolved ticket within its department. Closing the ticket ends the technician's active assignment. Cross-department escalation, email notifications and reopening are not implemented.

## Repository layout

| Directory | Contents |
|---|---|
| application/ | Flask source, local setup script, templates, CSS, dependencies and module installers |
| database/ | Schema, synthetic seed and reporting queries |
| diagrams/ | Editable UML activity diagrams, use case, ERD and architecture |
| documentation/ | Project charter, installation and publication guidance |
| requirements/ | System requirements |
| testing/ | Read-only verification queries and manual test report |
| security/ | Security assessment and limitations |
| reports/ | Sanitized demonstration CSV |
| screenshots/ | Reviewed screenshots of the local demonstration |

## Run locally

See [Installation Guide](documentation/Installation_Guide.md). The database must be initialized and a limited local database account configured before the app can start. Do not publish the .env file, database passwords, session secrets or real account data.

## Validation

See [System Test Report](testing/System_Test_Report.md) and [Security Assessment](security/Security_Assessment.md). Manual evidence from the local demonstration includes an end-to-end ticket lifecycle, five ticket audit events, equipment creation/update, account creation/deactivation, selected unauthorized-access checks and report export. Remaining test cases are explicitly marked pending. This is not a production security certification.

### Demonstration snapshot

The captured synthetic data contains 13 tickets, 8 unresolved, 5 completed (Resolved or Closed), 9 department rows in the exported CSV, 9 equipment records and 17 user accounts. These are sample counts, not measured outcomes for a real organization.

## Limitations

Local HTTP only; no production hosting, disaster recovery validation, comprehensive automated tests, MFA, SSO, notifications, cross-department escalation, ticket-to-asset linking workflow, formal deployment approval or independent security audit. Production use would require further review, testing and authorization.

## Credits

Developed by Adeniyi (MALOWA-cyber) as an independent IT portfolio
project demonstrating practical skills in systems analysis
and design, database management, application development,
access control, and IT service management.

All organizational records are synthetic and intended
for educational and demonstration purposes.
