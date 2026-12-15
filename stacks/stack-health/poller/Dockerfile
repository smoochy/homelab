FROM python:3.14-alpine@sha256:a5d0bf95b38e0fdbba2cc10f5097c6eb5ba679d9dd2272f8888c3169fe43182d

RUN pip install --no-cache-dir requests==2.32.3

COPY stack_health.py /app/stack_health.py

WORKDIR /app
CMD ["python", "-u", "/app/stack_health.py"]
