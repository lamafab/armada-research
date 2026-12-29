FROM mcr.microsoft.com/devcontainers/typescript-node:22-bookworm

# Native build dependencies for Rust/SQLite (armada-client) and Python tooling
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libsqlite3-dev \
    pkg-config \
    python3 \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Shared elan home accessible to all users (resolved per-project via lean-toolchain)
ENV ELAN_HOME=/usr/local/elan \
    PATH=/usr/local/elan/bin:$PATH

RUN mkdir -p "$ELAN_HOME" && chmod 777 "$ELAN_HOME" \
    && curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf \
    | sh -s -- -y --no-modify-path --default-toolchain none \
    && chmod -R a+w "$ELAN_HOME" \
    && elan --version
