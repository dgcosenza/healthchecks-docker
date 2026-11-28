# Changelog

All notable changes to this image are documented in this file.
Maintainer: **Daniel G. Cosenza from FNX Labs**.

<!-- changelog:auto -->

## [5.0.3] — 2026-11-28

### Automated Daily Build
- Verified components: Healthchecks `5.0.3`, Python `3.13 (Debian 13)`, Base OS `Debian 13.8 (trixie-slim)`.
- Architectures verified: `linux/amd64, linux/arm64` (native smoke tests + Dive efficiency gate).
- Upstream status: no new upstream release since previous build; refreshed base OS and dependencies.
- Vulnerability gate: **0 fixable findings of any severity** in Trivy and Grype (SBOM scan) (24 upstream-unfixed).
- Published multi-arch digest (Docker Hub + GHCR): `dgcosenza/healthchecks@sha256:eec8967d121cd0cc07fb058381fbc6d335513352ef92178886c2fd808e1ddcc2` (Cosign OIDC signed + SPDX/CycloneDX SBOM + SLSA L3 provenance).

---

## [5.0.3] — 2026-11-27

### Added
- Initial hardened multi-arch (`linux/amd64`, `linux/arm64`) Debian 13 (`trixie-slim`) + Python 3.13 Healthchecks `5.0.3` image with patched Python wheels, rootless execution, live `/health` probe, Cosign OIDC signing, SPDX/CycloneDX SBOMs, and SLSA Build L3 provenance.
