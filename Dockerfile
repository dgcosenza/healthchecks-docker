# syntax=docker/dockerfile:1.7

ARG DEBIAN_BASE=debian:13.8-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
ARG HEALTHCHECKS_VERSION=5.0.3

# ---- Stage 1: fetch tagged healthchecks/healthchecks source and compile patched wheels on Debian 13 Python 3.13 ----
FROM ${DEBIAN_BASE} AS builder

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG HEALTHCHECKS_VERSION
ARG DEBIAN_FRONTEND=noninteractive
WORKDIR /opt/healthchecks

# hadolint ignore=DL3013
RUN apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        git \
        libcurl4-openssl-dev \
        libffi-dev \
        libmariadb-dev \
        libpq-dev \
        pkg-config \
        python3 \
        python3-dev \
        python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && git clone --depth 1 --branch "v${HEALTHCHECKS_VERSION}" https://github.com/healthchecks/healthchecks.git /opt/healthchecks \
    && sed -i -E 's/^([Dd]jango(\[[^]]*\])?)==6\.1\.[0-3]([[:space:]]|$)/\1>=6.1.4,<6.2\3/' /opt/healthchecks/requirements.txt \
    && python3 -m venv /opt/healthchecks/.venv \
    && /opt/healthchecks/.venv/bin/pip install --no-cache-dir --upgrade pip setuptools wheel \
    && /opt/healthchecks/.venv/bin/pip install --no-cache-dir \
        apprise \
        gunicorn \
        mysqlclient \
        minio==7.2.20 \
        "psycopg[c]" \
        "msgpack>=1.2.3" \
        "oauthlib>=4.0.1" \
        "urllib3>=2.8.0" \
        -r /opt/healthchecks/requirements.txt \
    && (/opt/healthchecks/.venv/bin/pip uninstall -y pip setuptools wheel || true) \
    && rm -rf /opt/healthchecks/.venv/bin/pip* \
    && cp /opt/healthchecks/docker/fetchstatus.py /tmp/fetchstatus.py \
    && cp /opt/healthchecks/docker/gunicorn.conf.py /tmp/gunicorn.conf.py \
    && rm -rf /opt/healthchecks/.git /opt/healthchecks/.github /opt/healthchecks/stuff /opt/healthchecks/docker \
    && mv /tmp/fetchstatus.py /tmp/gunicorn.conf.py /opt/healthchecks/

# ---- Stage 2: hardened, rootless Debian 13 runtime (Debian Security-maintained Python 3.13) ----
FROM ${DEBIAN_BASE} AS runtime-root

ARG DEBIAN_FRONTEND=noninteractive

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    USE_GZIP_MIDDLEWARE=True \
    TZ=Etc/UTC \
    GUNICORN_PORT=8000 \
    PATH="/opt/healthchecks/.venv/bin:${PATH}"

WORKDIR /opt/healthchecks

RUN apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libcurl4t64 \
        libmariadb3 \
        libpq5 \
        python3 \
        tini \
        tzdata \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 1000 hc \
    && useradd --uid 1000 --gid 1000 --home-dir /data --shell /usr/sbin/nologin --create-home hc \
    && mkdir -p /data \
    && chown -R 1000:1000 /data

COPY --from=builder /opt/healthchecks/ /opt/healthchecks/
COPY --chmod=0755 scripts/run.sh /opt/healthchecks/run.sh

RUN rm -f /opt/healthchecks/hc/local_settings.py \
    && chmod 0755 /opt/healthchecks/fetchstatus.py /opt/healthchecks/manage.py \
    && DEBUG=False SECRET_KEY=build-key /opt/healthchecks/.venv/bin/python ./manage.py collectstatic --noinput \
    && DEBUG=False SECRET_KEY=build-key /opt/healthchecks/.venv/bin/python ./manage.py compress

# ---- Final stage: flattened rootfs (zero base-upgrade waste in Dive) ----
FROM scratch AS runtime

ARG HEALTHCHECKS_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/healthchecks-docker"

# hadolint ignore=DL3067
COPY --from=runtime-root / /

ENV PATH=/opt/healthchecks/.venv/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    USE_GZIP_MIDDLEWARE=True \
    TZ=Etc/UTC \
    GUNICORN_PORT=8000

WORKDIR /opt/healthchecks
VOLUME ["/data"]
EXPOSE 8000/tcp

USER 1000:1000

HEALTHCHECK --interval=30s --timeout=5s --start-period=25s --retries=3 \
    CMD ["/opt/healthchecks/.venv/bin/python", "/opt/healthchecks/fetchstatus.py"]

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/opt/healthchecks/run.sh"]

LABEL org.opencontainers.image.title="Healthchecks (Debian 13)" \
      org.opencontainers.image.description="Hardened, rootless multi-arch Healthchecks.io cron monitoring server built from official source on Debian 13 (trixie-slim), maintained by Daniel G. Cosenza from FNX Labs." \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/healthchecks" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.version="${HEALTHCHECKS_VERSION}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      io.github.dgcosenza.healthchecks.upstream_version="${HEALTHCHECKS_VERSION}"
