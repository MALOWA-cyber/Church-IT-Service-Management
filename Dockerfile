FROM python:3.14-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 APP_MODE=public_demo
WORKDIR /app/application
COPY application/requirements.txt application/requirements-cloud.txt ./
RUN pip install --no-cache-dir -r requirements-cloud.txt && useradd --system --uid 10001 --create-home appuser
COPY application/app.py application/db.py application/asset_inventory.py application/user_management.py application/service_reporting.py ./
COPY application/templates/ ./templates/
COPY application/static/ ./static/
USER appuser
CMD ["sh", "-c", "exec gunicorn --bind 0.0.0.0:${PORT:-8080} --workers 1 --threads 4 --timeout 30 --access-logfile - 'app:create_app()'"]
