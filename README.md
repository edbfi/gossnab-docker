<p align="center">
  <img src="docs/assets/gossnab-docker-logo.svg" alt="Gossnab logo" width="160" height="160">
</p>
<h1 align="center">gossnab-docker</h1>
<p align="center"><strong>Gossnab in a container, for CLIProxyAPI</strong></p>
<p align="center">
  <a href="https://github.com/edbfi/gossnab-docker/actions/workflows/call-build.yml?query=branch%3Arelease"><img src="https://img.shields.io/github/actions/workflow/status/edbfi/gossnab-docker/call-build.yml?branch=release&amp;event=push&amp;label=CI&amp;style=flat" alt="CI"></a>
  <a href="https://github.com/moby/moby" title="Moby source, the open-source foundation of Docker Engine"><img src="https://img.shields.io/badge/Docker-2496ED?style=flat&amp;logo=docker&amp;logoColor=white" alt="Docker"></a>
  <a href="https://github.com/edbfi/gossnab" title="Gossnab source"><img src="https://img.shields.io/badge/Gossnab-96323A?style=flat" alt="Gossnab"></a>
  <br>
  <a href="https://github.com/edbfi/gossnab-docker/blob/release/LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=flat" alt="Image license: GPL-3.0"></a>
</p>

[Gossnab](https://github.com/edbfi/gossnab#readme) serves CLIProxyAPI's model catalogs with newly released models added. This is its Docker image, for amd64 and arm64.

## Quick start

```bash
mkdir -p config
docker run -d --name gossnab --restart unless-stopped \
  -p 127.0.0.1:8318:8318 \
  -e PUID="$(id -u)" -e PGID="$(id -g)" -e TZ=Etc/UTC \
  -v "$PWD/config:/config" \
  ghcr.io/edbfi/gossnab-docker:release
```

Then add this to CLIProxyAPI's configuration and restart it:

```yaml
models:
  catalog: http://127.0.0.1:8318/models.json
  codex-catalog: http://127.0.0.1:8318/codex_client_models.json
```

Open <http://127.0.0.1:8318/status> to see what was added.

If CLIProxyAPI runs in Docker too, put both containers on the same user-defined network (`--network`) and use `gossnab` instead of `127.0.0.1` in both catalog addresses.

**The catalogs have no authentication.** Never make the port reachable from an untrusted network.

Gossnab needs no further setup. Its [environment variables](https://github.com/edbfi/gossnab/blob/main/docs/setup.md#environment-variables) work here too, except:

- **Port:** set `PORT`, not `GOSSNAB_PORT`.
- **Address and data:** leave `GOSSNAB_HOST` and `GOSSNAB_DATA_DIR` as the image sets them. Data is in `/config/data`.
- **Files:** give paths inside the container, such as `/config/gossnab.toml`.
- **[Management key](https://github.com/edbfi/gossnab/blob/main/docs/setup.md#management-key)** (optional, for new Codex models): save it as `config/cpa_key`, run `chmod 600 config/cpa_key` and set `GOSSNAB_CPA_KEY_FILE=/config/cpa_key`. It gives full control of CLIProxyAPI, so let only the `PUID` user read it.
- **CLIProxyAPI's address,** required with the key: set `GOSSNAB_CPA_URL` to `http://<container name>:8317`. If it runs on the host, add `--add-host=host.docker.internal:host-gateway` and use `http://host.docker.internal:8317`. Allow remote management in CLIProxyAPI.

Compose and image tags: **[full documentation](https://web.edb.fi/containers/gossnab/)**.

## License

[GPL-3.0](LICENSE) for this image. Gossnab is [AGPL-3.0-or-later](https://github.com/edbfi/gossnab/blob/main/LICENSE), and the other bundled software keeps its own licenses.
