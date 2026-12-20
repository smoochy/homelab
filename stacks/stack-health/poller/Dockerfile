FROM python:3.14-alpine@sha256:9d944bbbe74e157fd2489f44c5217fdf29c5edde90a11f1a99626570ae0ce193

RUN pip install --no-cache-dir requests==2.32.3

COPY stack_health.py /app/stack_health.py

WORKDIR /app
CMD ["python", "-u", "/app/stack_health.py"]
