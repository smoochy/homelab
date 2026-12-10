FROM python:3.14-alpine@sha256:612257d84643cd0004760235eac1b33ca0b4b7d45910a9644033020e9a316487

RUN pip install --no-cache-dir requests==2.32.3

COPY stack_health.py /app/stack_health.py

WORKDIR /app
CMD ["python", "-u", "/app/stack_health.py"]
