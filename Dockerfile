FROM ubuntu:22.04 AS build
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends g++ libsqlite3-dev ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY CHARIVA/backend/ ./CHARIVA/backend/
RUN g++ -std=c++17 -O2 -pthread CHARIVA/backend/main.cpp -o /chariva_backend -lsqlite3

FROM ubuntu:22.04
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends libsqlite3-0 ca-certificates curl && rm -rf /var/lib/apt/lists/* \
    && useradd -r -u 10001 -m chariva
USER chariva
ENV CHARIVA_DB=/home/chariva/chariva.db
EXPOSE 8080
COPY --from=build /chariva_backend /usr/local/bin/chariva_backend
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD curl -fsS http://127.0.0.1:${PORT:-8080}/api/health || exit 1
CMD ["chariva_backend"]
