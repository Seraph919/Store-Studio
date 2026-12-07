FROM alpine:latest

RUN apk upgrade --no-cache && \
    apk add --no-cache postgresql18-client && \
    mkdir -p /backups && \
    chown postgres:postgres /backups

COPY --chown=postgres:postgres --chmod=755 script.sh /script/script.sh

USER postgres

ENTRYPOINT [ "/script/script.sh" ]

