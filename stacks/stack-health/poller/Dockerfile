FROM python:3.14-alpine@sha256:9585527f17c3a40b81ccc6ddaedf7c50752e761dab54968009f7a4b634d4cc67

RUN pip install --no-cache-dir requests==2.32.3

COPY stack_health.py /app/stack_health.py

WORKDIR /app
CMD ["python", "-u", "/app/stack_health.py"]
