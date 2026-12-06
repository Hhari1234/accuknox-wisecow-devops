FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive \
    SRVPORT=4499 \
    PATH="/usr/games:${PATH}"

RUN apt-get update \
    && apt-get install -y --no-install-recommends bash ca-certificates cowsay fortune-mod fortunes-min netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/wisecow

COPY wisecow.sh /opt/wisecow/wisecow.sh

RUN chmod 0755 /opt/wisecow/wisecow.sh \
    && chown -R nobody:nogroup /opt/wisecow

USER nobody

EXPOSE 4499

ENTRYPOINT ["/opt/wisecow/wisecow.sh"]
