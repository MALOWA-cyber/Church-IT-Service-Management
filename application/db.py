"""Local MySQL configuration and connection helpers."""
from pathlib import Path
from dotenv import dotenv_values
import mysql.connector

ROOT = Path(__file__).resolve().parent.parent

def load_config():
    values = dotenv_values(ROOT / ".env", interpolate=False)
    required = ("DB_HOST", "DB_PORT", "DB_USER", "DB_PASSWORD", "DB_NAME", "SECRET_KEY")
    if any(not values.get(key) for key in required):
        raise RuntimeError("Run application/setup_local.py before starting the application.")
    return values

def connect(config):
    return mysql.connector.connect(
        host=config["DB_HOST"], port=int(config["DB_PORT"]),
        user=config["DB_USER"], password=config["DB_PASSWORD"],
        database=config["DB_NAME"], connection_timeout=8,
        autocommit=False,
    )
