"""Configure the local Church IT Service Management prototype.

Run from the project root using the virtual environment's Python.
The script prompts for the application DB password without echo,
checks the database, and creates local-only credentials.
"""
from pathlib import Path
from getpass import getpass, GetPassWarning
import json
import secrets
import subprocess
import warnings

import mysql.connector
from dotenv import dotenv_values

ROOT = Path(__file__).resolve().parent.parent
ENV_FILE = ROOT / ".env"
IGNORE_FILE = ROOT / ".gitignore"
EXAMPLE_FILE = ROOT / ".env.example"

IGNORE_PATTERNS = [
    ".env",
    ".env.*",
    "!.env.example",
    ".venv/",
    "__pycache__/",
    "*.py[cod]",
    "*.log",
    "instance/",
    "*.key",
    "*.pem",
    ".pytest_cache/",
    ".vscode/",
]


def ensure_ignore():
    """Add missing secret/cache ignores while preserving existing rules."""
    previous = IGNORE_FILE.read_text(encoding="utf-8-sig") if IGNORE_FILE.exists() else ""
    existing = set(previous.splitlines())
    missing = [line for line in IGNORE_PATTERNS if line not in existing]
    if missing:
        IGNORE_FILE.write_text(
            (previous.rstrip() + "\n" if previous.strip() else "")
            + "\n".join(missing) + "\n", encoding="utf-8"
        )
    # If the project is already a repository, refuse to write tracked secrets.
    try:
        tracked = subprocess.run(
            ["git", "-C", str(ROOT), "ls-files", "--error-unmatch", "--", ".env"],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            check=False,
        )
        if tracked.returncode == 0:
            raise RuntimeError(".env is already tracked by Git. Stop and remove it from tracking before continuing.")
    except FileNotFoundError:
        pass


def configuration(password):
    return {
        "DB_HOST": "127.0.0.1",
        "DB_PORT": "3306",
        "DB_USER": "church_app",
        "DB_PASSWORD": password,
        "DB_NAME": "church_it_service_management",
        "SECRET_KEY": secrets.token_hex(32),
    }


def render_env(values):
    # JSON-style double-quoted strings safely preserve special characters.
    # The application reads them with dotenv interpolation disabled.
    return "".join(f"{key}={json.dumps(value, ensure_ascii=False)}\n" for key, value in values.items())


def check_connection(config):
    conn = mysql.connector.connect(
        host=config["DB_HOST"], port=int(config["DB_PORT"]),
        user=config["DB_USER"], password=config["DB_PASSWORD"],
        database=config["DB_NAME"], connection_timeout=8,
    )
    try:
        cursor = conn.cursor()
        try:
            cursor.execute("SELECT COUNT(*) FROM tickets")
            return cursor.fetchone()[0]
        finally:
            cursor.close()
    finally:
        conn.close()


def main():
    if not (ROOT / "database").is_dir():
        raise SystemExit("Save setup_local.py inside the project's application folder before running.")
    ensure_ignore()
    example = {"DB_HOST": "127.0.0.1", "DB_PORT": "3306",
               "DB_USER": "church_app", "DB_PASSWORD": "REPLACE_WITH_LOCAL_PASSWORD",
               "DB_NAME": "church_it_service_management", "SECRET_KEY": "GENERATE_LOCALLY"}
    if not EXAMPLE_FILE.exists():
        EXAMPLE_FILE.write_text(render_env(example), encoding="utf-8")
    print("Church IT Service and Support Management System")
    print("Git ignore rules and sample configuration are ready.")
    if ENV_FILE.exists():
        print("Existing .env detected; testing it without changing your credentials.")
        config = dotenv_values(ENV_FILE, interpolate=False)
        if any(not config.get(key) for key in example):
            raise SystemExit("Existing .env is missing required settings. Review it privately.")
    else:
        warnings.simplefilter("error", GetPassWarning)
        try:
            password = getpass("Enter the MySQL church_app password (hidden): ")
        except GetPassWarning:
            raise SystemExit("Hidden input is unavailable. Run this script in an interactive PowerShell window.")
        if not password:
            raise SystemExit("A database password is required.")
        config = configuration(password)
    try:
        count = check_connection(config)
    except mysql.connector.Error as exc:
        # Never print the configuration or secret values.
        raise SystemExit(f"MySQL connection failed (error {exc.errno}). Verify the application account, password, and running MySQL service.")
    if not ENV_FILE.exists():
        # Exclusive creation avoids replacing an existing configuration.
        with ENV_FILE.open("x", encoding="utf-8") as handle:
            handle.write(render_env(config))
    print("SUCCESS: Python connected to MySQL.")
    print(f"Total support tickets: {count}")
    print("Local .env configured. Do not upload or display this file.")
    print("Keep .env.example in GitHub; keep .env private.")


if __name__ == "__main__":
    main()
