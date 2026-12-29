# Faith Connect | Connected Ministry

**IT Service & Support Management System**

[![Live demo](https://img.shields.io/badge/Live%20Demo-Faith%20Connect-204ca8)](https://church-it-web-production.up.railway.app/) ![Python](https://img.shields.io/badge/Python-Flask-204ca8) ![Database](https://img.shields.io/badge/Database-MySQL-204ca8) ![Deployment](https://img.shields.io/badge/Deployment-Railway-d63445) ![Tests](https://img.shields.io/badge/Automated%20Tests-6%2F6%20Passed-15714b)

**[Explore the live application](https://church-it-web-production.up.railway.app/)**

Faith Connect is an independent IT service management (ITSM) portfolio project that models how a ministry can organize technical support requests, coordinate service delivery, track equipment, and measure department performance. It replaces a modeled informal, verbal-request process with a centralized ticketing workflow and role-based dashboards.

The public application uses fictional identities and synthetic records. No password is required to explore the demo; all modifications are disabled online.

## Business problem

When technical support requests are communicated informally, teams may have limited visibility into outstanding issues, ownership, resolution times, and equipment status. Faith Connect addresses these challenges by providing a structured service desk with category-based ticket routing, documented assignment and resolution workflows, centralized asset records, and management reporting.

The prototype covers common ministry technology needs, including computers, networking, cameras, livestreaming, microphones, sound systems, and lighting.

## Key capabilities

| Capability | Function |
| --- | --- |
| Service dashboard | Ticket totals, backlog, completed work, completion rate, average resolution time, and status distribution |
| Ticket management | Request submission, category-based routing, prioritization, assignments, progress tracking, resolution, and closure in the local prototype |
| Equipment inventory | Central equipment register with operational, maintenance, and retired status |
| Role-based access | Five distinct user roles with server-side permissions and scoped records |
| Service reporting | Department performance, category, priority, and status analysis; aggregate CSV export |
| User management | Authorized management of synthetic non-administrator accounts in local mode |
| Auditability | Local audit logging and ticket event history |
| User experience | Responsive sidebar, branded welcome page, accessible theme controls, and persistent light/dark mode |

## Service lifecycle

```mermaid
flowchart LR
    A["Requester submits issue"] --> B["Open"]
    B --> C["Supervisor assigns technician"]
    C --> D["Assigned"]
    D --> E["In Progress"]
    E --> F["Resolved"]
    F --> G["Supervisor reviews"]
    G --> H["Closed"]
```

A request is routed to the responsible support department according to its category. The supervisor reviews priority, assigns an active technician, and reviews the documented resolution before closure. Ticket events preserve the workflow history.

The lifecycle above is implemented in the editable local prototype. The public demo displays existing ticket records without allowing visitors to create or change them.

## Access control

| Role | Authorized visibility | Local workflow responsibilities |
| --- | --- | --- |
| Requester | Own submitted tickets | Submit support requests |
| Technician | Active assigned tickets | Start work and record resolution |
| Department Supervisor | Tickets routed to their department | Review priority, assign technicians, and close tickets |
| System Administrator | All tickets, inventory, user management, service reports | Manage permitted synthetic accounts and equipment |
| Church Management | Organization-wide aggregate reports | Review performance and export department-level data |

The administrator is deliberately not a substitute for technician or supervisor ticket-workflow permissions. In public demo mode, all five roles are fictional, and the application enforces read-only access.

## System architecture

```mermaid
flowchart TB
    U["Browser / mobile device"] -->|"HTTPS"| W["Railway web service"]
    W --> G["Gunicorn + Flask"]
    G --> R["Role authorization and demo restrictions"]
    R -->|"Private network / SELECT-only account"| M[("MySQL service")]
    G --> T["Jinja templates + CSS + JavaScript"]
    T --> U
```

The application uses a Python web backend and relational database. A separate Railway web service hosts the containerized application; the MySQL service stores synthetic application data. The demo uses a dedicated read-only database account rather than the database administrator account.

### Technology stack

| Layer | Technologies |
| --- | --- |
| Frontend | HTML, CSS, JavaScript, Jinja templates |
| Backend | Python, Flask, Flask-WTF, Werkzeug |
| Database | MySQL, MySQL Connector/Python, SQL |
| Reporting | SQL aggregation, dashboard visualization, CSV export |
| Hosting | Docker, Gunicorn, Railway |
| Development | Git, GitHub, PowerShell, MySQL Workbench |
| Testing | Python unittest, mocked database route tests, manual browser tests |

## Relational data model

The database contains nine tables:

- **departments** — organizational departments and service routing
- **roles** — application access roles
- **users** — synthetic identities and role/department references
- **ticket_categories** — support issue classifications
- **tickets** — requests, status, priority, timestamps, and resolution information
- **ticket_assignments** — technician assignment records
- **ticket_events** — ticket lifecycle history
- **assets** — equipment inventory
- **audit_logs** — local application activity records

Relationships connect users, roles, departments, tickets, assignments, and equipment, supporting a structured relational design and department-level analysis.

## Security and privacy

The project implements security controls appropriate to a learning prototype:

- Server-side role and object authorization.
- CSRF protection for state-changing requests.
- Parameterized SQL queries and server-side validation.
- Password hashing and authenticated sessions in local mode.
- Session invalidation following relevant account changes in local mode.
- A dedicated public-demo MySQL account with SELECT-only permissions and restricted user columns.
- Denial of public modification routes, separate synthetic cloud data, and aggregate-only management reporting.
- Secure session cookies in public mode and security response headers.
- Environment-based cloud secrets, kept outside the repository.
- Non-root application container and a health-check endpoint.

Public demo role selection is a simulation, not production authentication. All public records are synthetic. The demo does not represent a production security certification or contain real ministry service data.

## Validation

The automated public-demo test suite completed **6 of 6 tests successfully**, using a mocked database connection.

| Test area | Result |
| --- | --- |
| Invalid demo role and CSRF handling | Passed |
| Normal local sign-in page | Passed |
| Logout and mocked health endpoint | Passed |
| Public modification routes blocked | Passed |
| Role permission and CSV export checks | Passed |
| Demo role selection | Passed |
| Live five-role browser walkthrough | Passed (manual) |
| Light/dark mode and theme persistence | Passed (manual) |
| Mobile responsiveness | Passed (manual) |

The live deployment was also confirmed to reach the MySQL service and display the seeded records. These checks are functional validation, not a penetration test or a comprehensive production audit.

### Demo dataset

At the time of validation, the live demo contained **12 support tickets**, **8 equipment records**, and **16 synthetic users**. The administrator dashboard displayed 8 unresolved tickets, 4 completed tickets, a 33.3% completion rate, and an average resolution time of 3 hours. These are demonstration metrics, not actual organizational performance.

## Explore the project

1. Open the [live demo](https://church-it-web-production.up.railway.app/).
2. Choose a fictional role and select **Explore dashboard**.
3. Review the dashboard and authorized navigation.
4. Switch roles to compare access scopes and reporting.
5. Try light/dark mode and the mobile layout.
6. Exit the demo when finished.

No registration or personal information is required. Availability depends on the cloud service.

## Repository guide

```text
application/
  app.py                 Flask application and service workflow
  db.py                  Database configuration and connection
  asset_inventory.py     Equipment inventory
  user_management.py     Account administration
  service_reporting.py   Reports and CSV exports
  templates/             Jinja page templates
  static/                Branding, styles, and theme controls
database/                Relational schema, synthetic seed data, SQL reporting
cloud/
  DEPLOYMENT.md           Railway setup guide
  test_public_demo.py    Automated public-demo tests
  01_create_demo_reader.sql
Dockerfile                Container build and Gunicorn start command
```

The `railway-demo` branch contains the deployed public-demo configuration and Faith Connect branding. The editable local prototype supports password-based authentication and write workflows. Use a separate test database for local development; never connect local editing tools to the public demo with administrator credentials.

### Run automated tests locally

From the repository root, with the Python virtual environment and required packages installed:

```powershell
.\.venv\Scripts\python.exe .\cloud\test_public_demo.py
```

The tests use a mocked connection, so no cloud database password is needed. See [cloud/DEPLOYMENT.md](cloud/DEPLOYMENT.md) for deployment details.

For an existing local setup, initialize the synthetic database with the project schema and seed scripts, configure a restricted local application account, and run `application/setup_local.py`. Provision a synthetic test identity using `application/provision_demo_user.py` before starting the local Flask application. Keep local secrets private.

## Project scope and future development

Faith Connect is an independent portfolio prototype, not an official service platform of any church or organization. Future enhancements could include notification delivery, service-level agreement tracking, equipment-to-ticket linkage, broader automated integration testing, and production-grade authentication and recovery.

## Technical Documentation

- [System Architecture](diagrams/System_Architecture_Diagram.drawio)
- [Entity Relationship Diagram](diagrams/Church_IT_Service_Management_ERD.drawio)
- [As-Is Business Process](diagrams/As_Is_Activity_Diagram.drawio)
- [To-Be Business Process](diagrams/To_Be_Activity_Diagram.drawio)
- [UML Use Case Diagram](diagrams/UML_Use_Case_Diagram.drawio)
- [Security Assessment](security/Security_Assessment.md)
- [System Test Report](testing/System_Test_Report.md)
- [SQL Verification Scripts](testing/)

## Author

**Adeniyi MALOWA-cyber**

Information technology management and cybersecurity portfolio project by Adeniyi showcasing business process analysis, relational database design, service management, access control, software development, reporting, and cloud deployment.
