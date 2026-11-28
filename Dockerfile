# syntax=docker/dockerfile:1.7

ARG PYTHON_BASE=python:3.14.10-slim-trixie@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604
ARG HEALTHCHECKS_VERSION=5.0.3
ARG PYTHON_VERSION=3.14.10

# ---- Stage 1: fetch tagged healthchecks/healthchecks source and compile patched wheels ----
FROM ${PYTHON_BASE} AS builder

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
    && rm -rf /var/lib/apt/lists/* \
    && git clone --depth 1 --branch "v${HEALTHCHECKS_VERSION}" https://github.com/healthchecks/healthchecks.git /opt/healthchecks \
    && pip install --no-cache-dir --upgrade pip setuptools wheel \
    && pip wheel --no-cache-dir --wheel-dir /wheels \
        apprise \
        gunicorn \
        mysqlclient \
        minio==7.2.20 \
        "psycopg[c]" \
        "msgpack>=1.2.3" \
        "oauthlib>=4.0.1" \
        "urllib3>=2.8.0" \
        -r /opt/healthchecks/requirements.txt \
    && cp /opt/healthchecks/docker/fetchstatus.py /tmp/fetchstatus.py \
    && cp /opt/healthchecks/docker/gunicorn.conf.py /tmp/gunicorn.conf.py \
    && rm -rf /opt/healthchecks/.git /opt/healthchecks/.github /opt/healthchecks/stuff /opt/healthchecks/docker \
    && mv /tmp/fetchstatus.py /tmp/gunicorn.conf.py /opt/healthchecks/

# ---- Stage 2: hardened, non-root Debian 13 + Python 3.14 runtime ----
FROM ${PYTHON_BASE} AS runtime

ARG HEALTHCHECKS_VERSION
ARG PYTHON_VERSION
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/healthchecks-docker"
ARG DEBIAN_FRONTEND=noninteractive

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
      io.github.dgcosenza.healthchecks.upstream_version="${HEALTHCHECKS_VERSION}" \
      io.github.dgcosenza.healthchecks.python_version="${PYTHON_VERSION}"

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    USE_GZIP_MIDDLEWARE=True \
    TZ=Etc/UTC \
    GUNICORN_PORT=8000

WORKDIR /opt/healthchecks

# hadolint ignore=DL3013
RUN --mount=type=bind,target=/wheels,source=/wheels,from=builder \
    apt-get update \
    && apt-get -y upgrade \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        libcurl4t64 \
        libmariadb3 \
        libpq5 \
        tini \
        tzdata \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir --no-index --find-links=/wheels /wheels/*.whl \
    && (python3 -m pip uninstall -y pip setuptools wheel || true) \
    && rm -rf /usr/local/lib/python3.*/ensurepip /usr/local/bin/pip* \
    && groupadd --gid 1000 hc \
    && useradd --uid 1000 --gid 1000 --home-dir /data --shell /usr/sbin/nologin --create-home hc \
    && mkdir -p /data \
    && chown -R 1000:1000 /data

COPY --from=builder /opt/healthchecks/ /opt/healthchecks/
COPY --chmod=0755 scripts/run.sh /opt/healthchecks/run.sh

RUN rm -f /opt/healthchecks/hc/local_settings.py \
    && chmod 0755 /opt/healthchecks/fetchstatus.py /opt/healthchecks/manage.py \
    && DEBUG=False SECRET_KEY=build-key ./manage.py collectstatic --noinput \
    && DEBUG=False SECRET_KEY=build-key ./manage.py compress

VOLUME ["/data"]
EXPOSE 8000/tcp

USER 1000:1000

HEALTHCHECK --interval=30s --timeout=5s --start-period=25s --retries=3 \
    CMD ["/opt/healthchecks/fetchstatus.py"]

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/opt/healthchecks/run.sh"]
