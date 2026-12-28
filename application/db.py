"""Separate local and Railway public-demo database configuration."""
import os
from pathlib import Path
from dotenv import dotenv_values
import mysql.connector

ROOT = Path(__file__).resolve().parent.parent

def load_config():
    mode = os.environ.get("APP_MODE", "local")
    if mode not in ("local", "public_demo"):
        raise RuntimeError("Unknown application mode.")
    if os.environ.get("RAILWAY_PROJECT_ID") and mode != "public_demo":
        raise RuntimeError("Railway requires public_demo mode.")
    required = ("DB_HOST", "DB_PORT", "DB_USER", "DB_PASSWORD", "DB_NAME", "SECRET_KEY")
    if mode == "public_demo":
        values = {key: os.environ.get(key) for key in required}
        if any(not values.get(key) for key in required):
            raise RuntimeError("Set the required Railway service variables first.")
        if values["DB_USER"] != "church_demo_reader":
            raise RuntimeError("Public demo requires the dedicated read-only account.")
        if len(values["SECRET_KEY"]) < 32 or values["SECRET_KEY"] == "GENERATE_LOCALLY":
            raise RuntimeError("Set a strong random cloud session secret.")
        if not values["DB_HOST"].endswith(".railway.internal"):
            raise RuntimeError("Public demo requires the Railway private database hostname.")
    else:
        values = dict(dotenv_values(ROOT / ".env", interpolate=False))
        if any(not values.get(key) for key in required):
            raise RuntimeError("Run application/setup_local.py before starting the application.")
    values["APP_MODE"] = mode
    return values

def connect(config):
    return mysql.connector.connect(
        host=config["DB_HOST"], port=int(config["DB_PORT"]),
        user=config["DB_USER"], password=config["DB_PASSWORD"],
        database=config["DB_NAME"], connection_timeout=8,
        autocommit=False,
    )
