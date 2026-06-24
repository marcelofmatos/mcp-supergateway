# mcp-supergateway

Imagem Docker **genérica** para rodar servidores **MCP escritos em Python** como
**streamable-HTTP**, usando [supergateway](https://github.com/supercorp-ai/supergateway)
como bridge `stdio→HTTP`. Junta, numa imagem só: **node** (supergateway) + **python3** +
**uv/uvx** (resolve pacotes Python do PyPI em runtime).

Publicada em `ghcr.io/marcelofmatos/mcp-supergateway` (SemVer + `latest`) pelo GitHub Actions.

## Como usar

O servidor MCP específico é escolhido no `command` do serviço — não vai código no build,
o pacote vem do PyPI via `uvx`:

```yaml
services:
  portainer-eveo:
    image: ghcr.io/marcelofmatos/mcp-supergateway:latest
    command:
      - sh
      - -c
      - "supergateway --stdio 'uvx --from mcp-portainer~=2.42.0 mcp-portainer' --outputTransport streamableHttp --stateful --streamableHttpPath /mcp --port 8080 --healthEndpoint /health"
    environment:
      PORTAINER_URL: https://...
      PORTAINER_API_KEY: ...
    volumes:
      - uv-cache:/root/.cache/uv   # cache do uv (evita re-resolver a cada boot)
```

- **`--stateful`**: um filho MCP por sessão (`Mcp-Session-Id`) — várias sessões simultâneas.
- **`/health`**: responde `ok` (use no healthcheck).
- **`uv-cache`**: monte um volume em `/root/.cache/uv` para cache dos pacotes.

## O que tem na imagem

| Componente | Para quê |
|---|---|
| `node:22` + `supergateway` (global) | bridge stdio→streamable-HTTP |
| `python3` (do sistema) | runtime dos MCP em Python |
| `uv`/`uvx` (de `ghcr.io/astral-sh/uv`) | resolve/instala o pacote MCP do PyPI |

## Release

Actions → **Release and build** (patch/minor/major) → publica
`ghcr.io/marcelofmatos/mcp-supergateway` (`X.Y.Z`, `X.Y`, `X`, `latest`).
