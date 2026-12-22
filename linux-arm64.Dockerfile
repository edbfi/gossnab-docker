# syntax=docker/dockerfile:1
# check=skip=InvalidDefaultArgInFrom
ARG UPSTREAM_IMAGE
ARG UPSTREAM_TAG_SHA

FROM ghcr.io/astral-sh/uv:alpine AS builder
RUN apk add --no-cache curl
ARG VERSION
RUN mkdir /build && \
    curl -fsSL "https://github.com/edbfi/gossnab/archive/${VERSION}.tar.gz" \
      | tar xzf - -C "/build" --strip-components=1
WORKDIR /build
ENV UV_PYTHON_INSTALL_DIR=/opt/python
# `uv sync` compiles only the virtual environment, not the standard library.
RUN uv python install --managed-python --compile-bytecode && \
    uv sync --managed-python --no-dev --frozen --compile-bytecode --no-editable


FROM ${UPSTREAM_IMAGE}:${UPSTREAM_TAG_SHA}
ARG IMAGE_STATS
ENV IMAGE_STATS=${IMAGE_STATS} PORT=8318 WEBUI_PORTS="8318/tcp,8318/udp" GOSSNAB_HOST="0.0.0.0" GOSSNAB_DATA_DIR="/config/data"
EXPOSE ${PORT}

# Retain the standalone interpreter path used by the virtual environment.
COPY --from=builder /opt/python /opt/python
COPY --from=builder /build/.venv "${APP_DIR}/.venv"

RUN mkdir -p "${CONFIG_DIR}/data" && \
    chmod -R u=rwX,go=rX "${APP_DIR}"

COPY root/ /
RUN find /etc/s6-overlay/s6-rc.d -name "run*" -execdir chmod +x {} +
