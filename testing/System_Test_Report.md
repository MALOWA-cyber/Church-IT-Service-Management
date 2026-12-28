# System test report

Project: Church IT Service and Support Management System  
Test environment: Windows PowerShell, Flask on localhost, MySQL 8.0.46, synthetic records.  
Evidence period: December 27–28, 2026.  
Method: manual application interaction and read-only MySQL verification. Not a complete automated regression suite.

## Recorded test results

PASS means the conversation's supplied screenshots show the expected result (the requester context for the negative tests is based on the prescribed test sequence). PENDING means additional evidence is required. Screenshots should be saved under screenshots/ with the recommended names; filenames may differ locally.

| ID | Test | Expected | Observed | Result |
|---|---|---|---|---|
| SYS-001 | Python/MySQL connectivity | Connection succeeds | Setup returned 12 seed tickets | PASS |
| SYS-002 | Administrator dashboard | 12 original seed tickets | 12, 8 unresolved, 4 completed | PASS |
| TKT-001 | Requester submits camera ticket | New Open ticket routed to Media | Ticket 13, Open, Medium | PASS |
| TKT-002 | Supervisor assignment | Assigned to active media technician | Assigned, High, Demo Media Technician | PASS |
| TKT-003 | Technician begins work | In Progress | Work Started event recorded | PASS |
| TKT-004 | Technician resolves | Resolved with summary | Resolved, simulated summary visible | PASS |
| TKT-005 | Supervisor closes | Closed, active assignment ends | Closed, no active assignment | PASS |
| TKT-006 | Ticket audit | Five actions with correct actors | Created, Assigned, Work Started, Resolved, Closed | PASS |
| AST-001 | Asset registration | Inventory count increases | 9 equipment records; DEMO-CAM-099 visible | PASS |
| AST-002 | Asset update and audit | Update recorded | ASSET_CREATED and ASSET_UPDATED displayed | PASS |
| IAM-001 | Account registration | New active Requester | 17 accounts, 5 active, 12 disabled | PASS |
| IAM-002 | Deactivation and audit | New account disabled | 17 accounts, 4 active, 13 disabled; USER_DISABLED | PASS |
| SEC-001 | Login as new requester | Authorized dashboard | Requester dashboard screenshot not supplied | PENDING |
| SEC-002 | Requester accesses /users | 403 | Forbidden | PASS |
| SEC-003 | Requester accesses /assets | 403 | Forbidden | PASS |
| SEC-004 | Requester accesses another user's ticket | 404 | Not Found for ticket 13 | PASS |
| SEC-005 | Disabled account attempts valid-password login | Generic denial | No screenshot supplied | PENDING |
| SEC-006 | Manager accesses /users, /assets, /tickets/13 | 403 each | No results supplied | PENDING |
| SEC-007 | Requester accesses /reports | 403 | No result supplied | PENDING |
| SEC-008 | POST without CSRF token | 400, no change | Not tested | PENDING |
| SEC-009 | Direct unauthorized workflow POST | Denied, no update | Not tested | PENDING |
| SEC-010 | Password change invalidates prior session | Reauthentication required | Not tested | PENDING |
| RPT-001 | Management dashboard | Aggregate 13/8/5 | 13 total, 8 unresolved, 5 complete, 38.5% | PASS |
| RPT-002 | CSV export and audit | REPORT_EXPORTED | Audit shows Demo Church Manager | PASS |
| RPT-003 | CSV reconciliation | Nine department rows, totals 13/8/5 | PowerShell import matches | PASS |

## Recorded defect and resolution

During assignment of ticket 13 the application returned HTTP 503 with MySQL error 1142. The technician eligibility check joined the read-only roles table using FOR UPDATE. The query was corrected to FOR SHARE without expanding permissions. Retesting produced an assigned ticket and subsequent end-to-end closure with all five audit events.

## CSV reconciliation

| Department | Total | Unresolved | Completed |
|---|---:|---:|---:|
| Children's Ministry | 0 | 0 | 0 |
| Church Administration | 0 | 0 | 0 |
| Finance | 0 | 0 | 0 |
| Hospitality | 0 | 0 | 0 |
| IT Department | 6 | 4 | 2 |
| Media and Livestreaming | 3 | 1 | 2 |
| Pastoral Office | 0 | 0 | 0 |
| Security | 1 | 1 | 0 |
| Sound and Audio-Visual | 3 | 2 | 1 |
| Total | 13 | 8 | 5 |

## Evidence and acceptance

Save only reviewed synthetic screenshots. Record missing tests honestly; do not mark them passed without observing results. Full production acceptance, performance, backup/restore and security testing are outside this prototype.
