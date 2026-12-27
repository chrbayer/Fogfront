# Built by server/build_docker.sh, which puts everything needed into the context.
FROM debian:bookworm-slim

# Push services such as ntfy are only reached over https.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Never root. The folder for /data on the host has to belong to 10001:10001.
RUN useradd --system --uid 10001 --home-dir /data --shell /usr/sbin/nologin fogfront \
 && install -d -o 10001 -g 10001 /data

# Owned by root, so the server cannot change its own files.
COPY server /app
COPY web /app/web

ENV FOGFRONT_PORT=8080 FOGFRONT_DATA=/data FOGFRONT_WEB=/app/web
VOLUME /data
EXPOSE 8080
USER 10001:10001

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD ["/app/bin/server", "--health"]
ENTRYPOINT ["/app/bin/server"]
