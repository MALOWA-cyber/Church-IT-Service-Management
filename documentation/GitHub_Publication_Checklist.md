# GitHub publication checklist

1. Confirm application works locally and complete or document pending tests.
2. Review charter, requirements, diagrams and screenshots. Keep an independent educational disclaimer; remove actual organization names/logos from public materials unless permission is obtained. Generic project title is sufficient.
3. Confirm final app.py includes the installed inventory, user and reporting modules; do not replace with older milestone ZIPs.
4. Verify .gitignore excludes .env, .venv/, __pycache__/, logs and secrets. Keep .env.example only if it contains placeholders.
5. Review all SQL files, especially manually created grant scripts, for any real passwords. Remove private dumps, access tokens, unrelated coursework and credentials. Do not export the users table with password hashes.
6. Use git status and inspect the files selected for staging before committing. Do not commit .env or confidential material, even to a private repo. If a credential was ever committed, rotate it and address the history before publication.
7. Stage only reviewed source, synthetic seed scripts, docs, diagrams and evidence. Use an initial commit message such as "Build local church IT service management prototype".
8. Create a private GitHub repository first. Review the rendered README, source, diagrams and screenshots, then make it public only when approved and sanitized.
9. Add the final repository link to the resume and portfolio; describe what was built and verified using synthetic data, not real operational outcomes.
