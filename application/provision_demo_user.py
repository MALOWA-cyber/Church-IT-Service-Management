"""Enable one synthetic application user with a locally chosen password."""
from argparse import ArgumentParser
from getpass import getpass, GetPassWarning
import warnings

from werkzeug.security import generate_password_hash
from db import connect, load_config

def main():
    parser = ArgumentParser()
    parser.add_argument("email", help="Existing synthetic user, ending in @example.invalid")
    parser.add_argument("--reset", action="store_true", help="Explicitly reset an already active demo account")
    args = parser.parse_args()
    email = args.email.strip().lower()
    if not email.endswith("@example.invalid"):
        raise SystemExit("Only synthetic accounts may be provisioned by this script.")
    conn = connect(load_config())
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("SELECT user_id, is_active FROM users WHERE email = %s", (email,))
        user = cursor.fetchone()
        if not user:
            raise SystemExit("No matching synthetic account was found.")
        if user["is_active"] and not args.reset:
            raise SystemExit("This account is already enabled. Use --reset only if you intend to change its password.")
        warnings.simplefilter("error", GetPassWarning)
        try:
            password = getpass("Choose a NEW application login password (at least 16 characters): ")
            confirm = getpass("Confirm the new password: ")
        except GetPassWarning:
            raise SystemExit("Hidden input is unavailable. Use an interactive PowerShell window.")
        if password != confirm or len(password) < 16:
            raise SystemExit("Passwords must match and contain at least 16 characters.")
        hashed = generate_password_hash(password)
        cursor.execute(
            "UPDATE users SET password_hash = %s, is_active = TRUE WHERE user_id = %s",
            (hashed, user["user_id"]),
        )
        cursor.execute(
            """INSERT INTO audit_logs (actor_user_id, action, entity_type, entity_id, details)
               VALUES (NULL, %s, 'user', %s, 'Demo account provisioned locally')""",
            ("DEMO_ACCOUNT_RESET" if user["is_active"] else "DEMO_ACCOUNT_ENABLED", user["user_id"]),
        )
        conn.commit()
        print(f"SUCCESS: Application login enabled for {email}")
        print("Use the new password at the web application's sign-in page.")
    except BaseException:
        conn.rollback()
        raise
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    main()
