FROM postgres:18-alpine

RUN mkdir -p /backups && \
    chown postgres:postgres /backups

COPY --chown=755 script.sh /script/script.sh

USER postgres

ENTRYPOINT [ "/script/script.sh" ]

