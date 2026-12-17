FROM python:3.14-alpine@sha256:d7ffdb684990c390c2d3c08cbafabc1083317c7ceb441fb85766e511a0825e72

RUN pip install --no-cache-dir requests==2.32.3

COPY stack_health.py /app/stack_health.py

WORKDIR /app
CMD ["python", "-u", "/app/stack_health.py"]
