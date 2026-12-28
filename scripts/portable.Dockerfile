FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake perl python3 ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /src
ENV LCA_MAX_GLIBC=2.36 PYTHONDONTWRITEBYTECODE=1
CMD ["make", "standalone-test"]
