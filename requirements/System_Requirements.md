# System Requirements Specification (SRS)



## 1. Project Information



- Project Name: Church IT Service and Support Management System

- Organization: Winners Chapel International Minnesota

- Author: MALOWA-cyber

- Date: December 27, 2026

- Version: 1.0

- Status: Proposed Prototype



## 2. Introduction



### 2.1 Purpose



The purpose of this system is to centralize technical support

requests, incident tracking, equipment management, and operational

reporting within a church environment.



### 2.2 Current Business Process



Technical issues are currently reported through verbal communication.

This creates risks of unrecorded incidents, communication gaps,

delayed resolutions, and limited accountability.



### 2.3 Proposed Solution



A web-based service management application that allows authorized

users to submit, assign, track, resolve, and report technical

support requests.



## 3. Stakeholders



- Church Administration

- IT Department

- Media and Livestreaming

- Sound and Audio-Visual

- Finance

- Children's Ministry

- Hospitality

- Pastoral Office

- Security



## 4. System User Roles



| Role | Responsibilities |

|---|---|

| Requester | Submit tickets and view own requests |

| Technician | Manage assigned support tickets |

| Department Supervisor | Monitor and escalate department tickets |

| System Administrator | Manage users, permissions and settings |

| Church Management | View reports and dashboards |



## 5. Functional Requirements



| ID | Requirement | Priority |

|---|---|---|

| FR-001 | Authenticate authorized users | High |

| FR-002 | Allow users to create support tickets | High |

| FR-003 | Classify tickets by department and category | High |

| FR-004 | Assign tickets to support personnel | High |

| FR-005 | Set ticket priority levels | High |

| FR-006 | Track ticket status and resolution history | High |

| FR-007 | Manage technical equipment inventory | High |

| FR-008 | Search and filter support tickets | Medium |

| FR-009 | Generate operational reports | Medium |

| FR-010 | Enforce role-based access control | High |

| FR-011 | Record system activities in audit logs | High |

| FR-012 | Export reports in CSV format | Medium |



## 6. Nonfunctional Requirements



| ID | Category | Requirement |

|---|---|---|

| NFR-001 | Security | Secure password hashing |

| NFR-002 | Performance | Target page loading time of three seconds under normal test conditions |

| NFR-003 | Usability | Responsive and user-friendly interface |

| NFR-004 | Data Integrity | Validate required input fields |

| NFR-005 | Recoverability | Database backup and restoration |

| NFR-006 | Privacy | Use synthetic demonstration data |

| NFR-007 | Maintainability | Modular code and documented components |



## 7. Support Ticket Categories



- Computer Hardware

- Computer Software

- Network and Internet

- Camera and Livestreaming

- Microphone and Audio Equipment

- Auditorium Lighting

- Parking Lot Lighting

- Other Technical Issues



## 8. Ticket Priority Levels



| Priority | Description |

|---|---|

| Critical | Major disruption to church operations |

| High | Significant technical issue requiring prompt attention |

| Medium | Standard technical support request |

| Low | Routine maintenance or minor issue |



Immediate electrical and safety hazards must be reported directly

to authorized personnel.



## 9. Ticket Status



1. Open

2. Assigned

3. In Progress

4. Resolved

5. Closed



## 10. Data Requirements



The proposed system will maintain the following records:



- Users

- Departments

- User roles

- Support tickets

- Ticket categories

- Ticket assignments

- Equipment inventory

- Resolution history

- Audit logs



## 11. Security Requirements



- User authentication

- Role-based access control (RBAC)

- Least-privilege access

- Password hashing

- Input validation

- SQL injection prevention

- Session management

- Audit logging

- Database backup and recovery



## 12. Reporting Requirements



The reporting dashboard will provide:



- Total support tickets

- Open and closed tickets

- Tickets by department

- Tickets by category

- Tickets by priority

- Average ticket resolution time

- Equipment inventory status



## 13. Proposed Technologies



- Python

- Flask

- MySQL

- HTML

- CSS

- Bootstrap

- Power BI

- Draw.io

- Git and GitHub



## 14. Acceptance Criteria



- Authorized users can log in successfully.

- Requesters can create and view their own tickets.

- Technicians can update assigned tickets.

- Administrators can manage users and equipment.

- Management can view operational reports.

- Unauthorized access attempts are denied.

- Ticket activities are recorded in audit logs.

- Required system test cases are successfully completed.



## 15. Project Disclaimer



This system is an independent educational portfolio prototype.

It is not an officially commissioned church system.

All demonstration data will be synthetic.


