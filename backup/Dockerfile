FROM postgres:19-alpine

RUN apk upgrade --no-cache && \
    rm -f /usr/local/bin/gosu && \
    mkdir -p /backups && \
    chown postgres:postgres /backups

COPY --chown=postgres:postgres --chmod=755 script.sh /script/script.sh
COPY --chown=postgres:postgres --chmod=755 restore.sh /script/restore.sh

USER postgres

ENTRYPOINT [ "/script/script.sh" ]
