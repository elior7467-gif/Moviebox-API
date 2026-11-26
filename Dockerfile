FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PORT=8000

WORKDIR /app

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY main.py api.py ./

# Run as non-root
RUN useradd --create-home --uid 1000 appuser
USER appuser

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import os,urllib.request as u; u.urlopen('http://127.0.0.1:%s/docs' % os.environ.get('PORT','8000'), timeout=4)" || exit 1

# Shell form so $PORT is honoured on Railway/Render/etc.
CMD uvicorn main:app --host 0.0.0.0 --port ${PORT}
