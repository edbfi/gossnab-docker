<p align="center">
  <img src="docs/assets/gossnab-docker-logo.svg" alt="gossnab-docker logo" width="160" height="160">
</p>

<h1 align="center">gossnab-docker</h1>

<p align="center"><strong>Multi-architecture Docker packaging for Gossnab</strong></p>

Docker packaging for [Gossnab](https://github.com/edbfi/gossnab), which serves CLIProxyAPI's model catalogs with newly released models added.

**Only the `nightly` image exists so far.** The `release` channel starts with the first Gossnab release.

The `release` branch builds the latest Gossnab release tag. The `nightly` branch builds the latest commit on `main`; do not treat a nightly image as a stable release.

## Usage

- `PUID`, `PGID`, `UMASK` and `TZ` work as on every Hotio image; the app runs as `PUID:PGID`.
- `GOSSNAB_*` variables are described in the [app README](https://github.com/edbfi/gossnab#readme). The image sets `GOSSNAB_HOST` and `GOSSNAB_DATA_DIR`; change the port with `PORT`.
- State lives in `/config/data` (mode 0700).
- `GOSSNAB_CPA_KEY_FILE` points to an optional CPA management key, mounted read-only and readable by `PUID`. That key gives full control of CPA.

```yaml
services:
  gossnab:
    image: ghcr.io/edbfi/gossnab-docker:nightly
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=Etc/UTC
    volumes:
      - /path/to/config:/config
    ports:
      - "127.0.0.1:8318:8318"   # only if CPA runs on the host
    healthcheck:
      test: ["CMD", "curl", "-fsS", "-o", "/dev/null", "http://localhost:8318/health"]
    stop_grace_period: 20s
```

The catalogs have no authentication, so never publish the port to an untrusted network. When CPA shares a Docker network with this container, no port is needed: use `http://gossnab:8318/models.json` and `http://gossnab:8318/codex_client_models.json`.

## Building

Images are built and published by the Hotio workflows in `edbfi/base-image`. `call-build.yml` runs on every push except to a branch named `workflows`, smoke-tests `/status` on linux/amd64 and linux/arm64, then publishes `ghcr.io/edbfi/gossnab-docker:<branch>`, `<branch>-<commit>` and `<branch>-<version>` (from `release` also `latest`). `call-update.yml` runs hourly and commits a new app version or base image to `meta.json`, which triggers a build.

To build locally, run `./build.sh update`, then `./build.sh amd64` or `./build.sh arm64` (needs `docker` and `jq`).

## License

- Docker packaging: [GPL-3.0 license](LICENSE).
- Application: [AGPL-3.0-or-later source repository](https://github.com/edbfi/gossnab).
