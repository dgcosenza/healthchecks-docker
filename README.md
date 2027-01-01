# Healthchecks - Hardened Debian 13 (trixie-slim) Cron & Job Monitoring

[![Daily CI](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/daily.yml)
[![OpenSSF Scorecard Workflow](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/scorecard.yml/badge.svg)](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/scorecard.yml)
[![Gitleaks Secret Scan](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/gitleaks.yml)
[![Public Content Check](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/public-check.yml)
[![Static Security](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/healthchecks-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/healthchecks-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/17212/badge)](https://www.bestpractices.dev/projects/17212)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fhealthchecks%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fhealthchecks%2Fsupply-chain.json)](https://github.com/dgcosenza/healthchecks-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fhealthchecks%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-0A7BBB?logo=spdx&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/releases/latest)
[![Base OS](https://img.shields.io/badge/base-Debian%2013%20(trixie--slim)-A81D33?logo=debian&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker#supported-architectures)
[![Healthcheck: CI Verified](https://img.shields.io/badge/healthcheck-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker#healthcheck)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/healthchecks-docker?label=version&logo=github)](https://github.com/dgcosenza/healthchecks-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/healthchecks-docker?label=released&logo=github)](https://github.com/dgcosenza/healthchecks-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/healthchecks-docker?logo=github)](https://github.com/dgcosenza/healthchecks-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/healthchecks?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/healthchecks)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/healthchecks/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/healthchecks)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/pkgs/container/healthchecks)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/healthchecks-docker/blob/main/LICENSE)
[![Upstream License](https://img.shields.io/badge/upstream-BSD--3--Clause-green?logo=opensourceinitiative&logoColor=white)](https://github.com/healthchecks/healthchecks/blob/master/LICENSE)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/healthchecks-docker?logo=github)](https://github.com/dgcosenza/healthchecks-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (Observability & Alerts):** Dead-man's-switch cron and background job monitoring service that alerts you immediately if scheduled backups, scripts, or timers fail to check in on time.

A hardened, rootless multi-arch **Healthchecks** (`healthchecks.io`) self-hosted cron and background-job monitoring server built from official `healthchecks/healthchecks` source on **Debian 13 (`trixie-slim`) + Python 3.13** - maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/healthchecks`](https://hub.docker.com/r/dgcosenza/healthchecks)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/healthchecks`](https://github.com/dgcosenza/healthchecks-docker/pkgs/container/healthchecks) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/healthchecks`](https://gitlab.com/dgcosenza/containers/container_registry/13089911) (identical signed digest)
- **Source Repository:** [`dgcosenza/healthchecks-docker`](https://github.com/dgcosenza/healthchecks-docker)

## Overview

`dgcosenza/healthchecks` is a drop-in, CVE-remediated replacement for the official `healthchecks/healthchecks` image. It compiles all native wheels (`psycopg[c]`, `mysqlclient`, `pycurl`, `apprise`, `minio`, `gunicorn`) in an isolated builder stage with patched Python dependencies, runs strictly as non-root `hc` (`UID/GID 1000:1000`) under `tini` PID 1, supports Docker secret files (`SECRET_KEY_FILE`, `DB_PASSWORD_FILE`), and probes the live database-backed `/health` endpoint via `fetchstatus.py`.

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| Healthchecks | `5.1` |
| Python | `3.13 (Debian 13)` |
| Base OS | `Debian 13.8 (trixie-slim)` |
| Architectures | `linux/amd64, linux/arm64` |
| Uncompressed size (per arch) | `amd64: 104.5 MB, arm64: 314.8 MB` |
| Last verified build (UTC) | `2027-01-01` |
| Published multi-arch digest | `dgcosenza/healthchecks@sha256:878182d42263843c0f9a53c59c500fc15e46faa0140dc3b883e9a10b911f56c6` |
| GHCR mirror | `ghcr.io/dgcosenza/healthchecks@sha256:878182d42263843c0f9a53c59c500fc15e46faa0140dc3b883e9a10b911f56c6` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/healthchecks@sha256:878182d42263843c0f9a53c59c500fc15e46faa0140dc3b883e9a10b911f56c6` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (32 upstream-unfixed) |
<!-- versions:end -->

## Supported Tags

Identical signed multi-arch digests are published to **Docker Hub** (`dgcosenza/healthchecks`), **GHCR** (`ghcr.io/dgcosenza/healthchecks`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/healthchecks`).

| Tag | Policy | Description |
| --- | --- | --- |
| `latest` | Moving | Latest verified multi-arch build passing all CVE, Dive, and smoke gates. |
| `<version>` (e.g. `5.0.3`) | Moving | Latest verified build for that Healthchecks release. |
| `<version>-<YYYYMMDD>` | **Immutable** | Date-stamped daily security rebuild. |
| `sha-<short>` | **Immutable** | Git commit tag from this repository. |

**Retention policy:** Floating/series tags (`latest`, version series) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays - see the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).
## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Live migrations, Gunicorn + alert/report workers, `/health` probe, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |
| `linux/arm64` | **Published & natively tested** | Live migrations, Gunicorn + alert/report workers, `/health` probe, Dive >= 95%, Trivy + Grype 0 fixable CVEs, Cosign OIDC, SLSA L3. |

## Quick Start

> **Volume ownership note:** `docker-compose.example.yml` defaults to a named Docker volume so non-root runtime permissions (`1000:1000`) are initialized automatically; if switching to a host bind mount, pre-create the directory owned by `1000:1000` (`mkdir -p ./data && chown 1000:1000 ./data`) before `docker compose up -d`.

```bash
mkdir -p ./data ./secrets && chown 1000:1000 ./data
openssl rand -hex 32 > ./secrets/hc_secret_key.txt
chmod 600 ./secrets/hc_secret_key.txt

docker run -d --name healthchecks --restart unless-stopped \
  --cap-drop ALL --security-opt no-new-privileges:true \
  -p 127.0.0.1:8000:8000 \
  -v "$(pwd)/data:/data" \
  -v "$(pwd)/secrets/hc_secret_key.txt:/run/secrets/hc_secret_key:ro" \
  -e DB=sqlite -e DB_NAME=/data/hc.sqlite \
  -e SECRET_KEY_FILE=/run/secrets/hc_secret_key \
  -e ALLOWED_HOSTS="127.0.0.1,localhost" -e SITE_ROOT="http://127.0.0.1:8000" \
  dgcosenza/healthchecks:latest
```

## Compose Example

See [`docker-compose.example.yml`](https://github.com/dgcosenza/healthchecks-docker/blob/main/docker-compose.example.yml).

## Configuration

Supports all official [Healthchecks environment variables](https://healthchecks.io/docs/self_hosted_configuration/) (`DB`, `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `SECRET_KEY`, `ALLOWED_HOSTS`, `SITE_ROOT`, `EMAIL_*`, `SMTPD_PORT`, `GUNICORN_PORT`, `GUNICORN_WORKERS`, `APPRISE_ENABLED`) plus Docker secret file helpers:

| Variable | Default | Description |
| --- | --- | --- |
| `SECRET_KEY_FILE` | *(empty)* | Path to secret file exported as `SECRET_KEY`. |
| `DB_PASSWORD_FILE` | *(empty)* | Path to secret file exported as `DB_PASSWORD`. |
| `GUNICORN_PORT` | `8000` | HTTP listening port. |
| `GUNICORN_WORKERS` | `4` | Number of Gunicorn worker processes. |
| `TZ` | `Etc/UTC` | Container timezone. |

**Ports:** `8000/tcp` (optional `SMTPD_PORT` when enabled). **Volumes:** `/data` (SQLite database when using `DB=sqlite`, owned by `1000:1000`). **User:** `hc` (`UID/GID 1000:1000`). **PID 1:** `tini`.

## Healthcheck

```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --start-period=25s --retries=3 \
  CMD ["/opt/healthchecks/fetchstatus.py"]
```

Probes `http://127.0.0.1:${GUNICORN_PORT}/health` (which bypasses `ALLOWED_HOSTS` and executes a live database check). Verified on `amd64` and `arm64`; do not disable in Compose.

## Upgrade / Migration from `healthchecks/healthchecks`

1. Back up your PostgreSQL/MySQL database or `/data/hc.sqlite` (ensure `/data` is owned by `1000:1000`).
2. Switch the image to `dgcosenza/healthchecks@sha256:<digest>`; `run.sh` executes `./manage.py migrate --noinput` automatically on startup.

## Supply-Chain Verification

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/healthchecks-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/healthchecks:latest

# Identical signed digests are also verifiable on Docker Hub (dgcosenza/healthchecks:latest) and GitLab (registry.gitlab.com/dgcosenza/containers/healthchecks:latest)

gh attestation verify oci://ghcr.io/dgcosenza/healthchecks:latest --owner dgcosenza
```

## Security

- **0 fixable vulnerabilities of any severity:** Hard-gated by **Trivy** (`UNKNOWN`–`CRITICAL`, `--ignore-unfixed`, exit 1) and **Grype** on Syft SPDX SBOM (`--only-fixed --fail-on negligible`) across both OS packages and Python wheels on `amd64` and `arm64`.
- **Rootless runtime & zero build tools:** Runs as UID/GID `1000:1000` with `cap_drop: [ALL]` and `no-new-privileges:true`; `build-essential` and `-dev` headers remain exclusively in Stage 1.
- Report issues via [`SECURITY.md`](https://github.com/dgcosenza/healthchecks-docker/blob/main/SECURITY.md).

## Build Locally

```bash
docker buildx build --platform linux/amd64 --load -t dgcosenza/healthchecks:local .
./tests/smoke.sh dgcosenza/healthchecks:local
```

## Update Policy

[`.github/workflows/daily.yml`](https://github.com/dgcosenza/healthchecks-docker/blob/main/.github/workflows/daily.yml) runs daily at **05:45 UTC** with `--no-cache`: resolves latest `healthchecks/healthchecks` release and `debian:13.8-slim` digest; rebuilds patched wheels on Debian Security-maintained Python 3.13; runs live smoke + Dive + Trivy + Grype gates on `amd64` and `arm64`; publishes identical Cosign-signed SLSA L3 digests to Docker Hub, GHCR, and GitLab Container Registry; syncs docs & Hub overview; and manages a single `ci-failure` issue.

## Design Decisions

- **Multi-stage wheel compilation with explicit transitive security floors:** Eliminates stale Python transitive CVEs (`urllib3`, `msgpack`, `oauthlib`, `setuptools`) and keeps compilers out of the runtime image.
- **Process group cleanup under `tini`:** Cleanly shuts down `gunicorn`, `sendalerts`, `sendreports`, and optional `smtpd` on `SIGTERM`.

## License

- **Packaging, scripts, workflows, and documentation (`packaging: MIT`):** [MIT License](https://github.com/dgcosenza/healthchecks-docker/blob/main/LICENSE) - copyright **Daniel G. Cosenza from FNX Labs**.
- **Upstream `healthchecks/healthchecks` (`upstream: BSD-3-Clause`):** [BSD-3-Clause License](https://github.com/healthchecks/healthchecks/blob/master/LICENSE). See [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/healthchecks-docker/blob/main/THIRD-PARTY-NOTICES.md).

## Credits

Maintained by **Daniel G. Cosenza from FNX Labs**. Upstream: [healthchecks/healthchecks](https://github.com/healthchecks/healthchecks).
