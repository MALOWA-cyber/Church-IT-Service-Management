# Milestone 4 — Equipment inventory
Stop server; extract update into project root; run application/install_inventory.py once, then start app.py. Installer patches two known anchors in app.py and base.html while preserving previous ticket features and least-privilege fix; makes temporary backups. No migration or database grants are required beyond existing assets INSERT/UPDATE and audit INSERT.

Administrator can list, register and edit equipment; other roles are denied. Asset tag must be unique. Records use Operational, Maintenance, Retired. No delete or asset-to-ticket linking UI yet. Asset change and audit log are one transaction. Use synthetic data only.

Local verification (pending): administrator creates DEMO-CAM-099 (if unused), edits status to Maintenance, confirms two audit records via testing/05_verify_inventory.sql, and checks a requester receives 403 at /assets.
