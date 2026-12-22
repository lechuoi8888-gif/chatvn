FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt "gunicorn>=23,<27"

COPY app.py .

EXPOSE 8080
# 1 worker vì SQLite và bộ đếm đăng nhập sai nằm trong 1 tiến trình
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "1", "--threads", "8", "app:app"]
