# Prototype security assessment

Scope: local educational application, synthetic data only. This is a design review and manual validation summary, not a penetration test, security certification or formal authorization.

## Controls

| Control | Implementation | Evidence / limitation |
|---|---|---|
| Authentication | Werkzeug password hashing, generic error, active account check | All five roles demonstrated across workflow/dashboard; disabled login still needs evidence |
| Authorization | Role and object checks in server-side routes | Requester denied /users, /assets, another user's ticket; additional negative tests pending |
| Least privilege | Restricted MySQL account and correction of locking query | Assignment succeeded following FOR SHARE fix without broad grants |
| CSRF | Flask-WTF token on POST forms | Configuration present; negative-token testing pending |
| SQL injection prevention | Parameterized values and fixed SQL fragments | Source design; comprehensive adversarial testing pending |
| Session handling | HttpOnly, SameSite=Lax, expiration, password-hash-derived version | Configured; reset invalidation not independently tested |
| Auditability | Ticket, asset, user and CSV audit records | Screenshots show expected event, actor and timestamp |
| Secret management | Private .env and example config; restricted account | Verify ignored/untracked before staging; no public secrets |
| Data minimization | Aggregate management view and export, synthetic identities | Management dashboard and CSV observed |
| Browser protections | no-store, frame restrictions, content-security policy, nosniff | Code-level design; header verification pending |

## Risks and limitations

Local HTTP is acceptable only for the loopback prototype; production would require HTTPS and secure cookies. No MFA/SSO, rate limiting, external audit log retention, backup/restore exercises, production monitoring, vulnerability scanning or independent penetration test have been verified. Database application permissions are table-level, so application-level authorization is essential. Audit records are protected from application-level updates/deletes by grants, but not immutable to a DB administrator. Do not treat this as compliance with RMF, DISA STIG, or other formal standards.

The application currently lacks cross-department escalation, business notifications, ticket-to-asset linking UI, ticket reopening, search/filter UI, and a web audit-log viewer. SQL-based audit review is demonstrated. Any further development should use requirements traceability and regression testing.

## Before publication

Review repository contents for secrets, live database content or institutional information. Use generic wording or obtain permission before publicly identifying an organization. All shared screenshots/CSV must contain synthetic information only; redact local account paths and browser profile details when visible. Document remaining gaps rather than claiming production readiness.
