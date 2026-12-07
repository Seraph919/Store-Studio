FROM postgres:18-alpine

RUN mkdir -p /backups && \
    chown postgres:postgres /backups

COPY --chown=postgres:postgres --chmod=755 script.sh /script/script.sh
COPY --chown=postgres:postgres --chmod=755 restore.sh /script/restore.sh

USER postgres

ENTRYPOINT [ "/script/script.sh" ]

