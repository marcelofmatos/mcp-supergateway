# Imagem GENÉRICA para servidores MCP escritos em Python, expostos via supergateway
# (bridge stdio→streamable-HTTP). Junta node (supergateway) + python + uv/uvx.
# O servidor MCP específico é escolhido no `command` do serviço, ex.:
#   supergateway --stdio 'uvx --from mcp-portainer~=2.42.0 mcp-portainer' --port 8080 ...
FROM node:22-bookworm-slim

ARG APP_VERSION=dev
LABEL org.opencontainers.image.source="https://github.com/marcelofmatos/mcp-supergateway"

RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*

# uv/uvx — resolve/instala pacotes Python (cache em volume; ver compose do consumidor)
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

# supergateway pré-instalado (não baixa via npx a cada boot)
RUN npm install -g supergateway

# usa o python3 do sistema, sem baixar interpretador próprio
ENV APP_VERSION=${APP_VERSION} \
    UV_PYTHON_PREFERENCE=only-system \
    UV_LINK_MODE=copy
