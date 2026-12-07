# Base image: official Python 3.13, slim variant (Debian without extra packages)
FROM python:3.13-slim
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/*

# Working directory inside the container
WORKDIR /app

# Dependencies first: this layer is rebuilt only when requirements.txt changes
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && pip uninstall -y pip \
    && useradd --create-home --uid 10001 appuser

USER 10001
# Application code
COPY . .

# vote listens on port 80 (hardcoded in app.py)
EXPOSE 80

# Production server instead of Flask's built-in one
CMD ["gunicorn", "app:app", "-b", "0.0.0.0:80", "--workers", "4", "--access-logfile", "-", "--error-logfile", "-"]