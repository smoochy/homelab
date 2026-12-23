FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

RUN apk add --no-cache curl ca-certificates tzdata

COPY trigger.sh /usr/local/bin/trigger.sh

CMD ["sh", "/usr/local/bin/trigger.sh"]
