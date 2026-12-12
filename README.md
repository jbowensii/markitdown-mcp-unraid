# markitdown-mcp-unraid

Builds [Microsoft MarkItDown](https://github.com/microsoft/markitdown)'s MCP server
(`markitdown-mcp`) into a GHCR container image for Unraid, served over **streamable
HTTP** so homelab services can call it to convert documents to Markdown.

Deployed on **Tower04** for **Paperless-ngx** and **Hindsight** document ingestion.

- Image: `ghcr.io/jbowensii/markitdown-mcp-unraid:latest` (built by GitHub Actions)
- Unraid template: `my-markitdown-mcp.xml` (canonical copy in
  [`jbowensii/unraid-templates`](https://github.com/jbowensii/unraid-templates))

## What it does

`markitdown-mcp` exposes a single MCP tool, `convert_to_markdown(uri)`, that converts a
resource named by an `http:`, `https:`, `file:`, or `data:` URI to Markdown. MarkItDown
handles PDF, Word, Excel, PowerPoint, images (with EXIF/OCR), audio (with transcription),
HTML, CSV, JSON, XML, ZIP, EPUB and more.

Run as a service it listens on HTTP:

- `http://<host>:3001/mcp` — streamable HTTP transport
- `http://<host>:3001/sse` — server-sent events transport

## ⚠️ Security posture (read before deploying)

Upstream is explicit: **the server does not support authentication**, and
`convert_to_markdown` **can read any file the server's user can access, or any data from
the network.** It is designed for local, trusted use.

Therefore this container:

- runs as `nobody:nogroup` (upstream default),
- is deployed **LAN-internal on a dedicated dockernet IP** — reachable by sibling
  Tower04 containers (Paperless, Hindsight, n8n), **never placed behind Nginx Proxy
  Manager and never exposed publicly**,
- ships **no host mounts by default.** Callers pass documents as `http:`/`https:`/`data:`
  URIs. Add a **read-only** bind mount only if a caller genuinely needs `file:` URI
  access, and mount only the specific directory required.

## Build

GitHub Actions (`.github/workflows/docker-publish.yml`) builds on every push to `main`
and pushes `:latest` + a short-SHA tag to GHCR. Images build in Actions, never on Unraid.

## Deploy on Unraid (Tower04)

1. Add the container from `my-markitdown-mcp.xml` (dedicated dockernet IP, port 3001,
   autostart on).
2. It pulls `ghcr.io/jbowensii/markitdown-mcp-unraid:latest`.
3. Verify: `POST http://<ip>:3001/mcp` with an MCP `initialize` then a `tools/call` of
   `convert_to_markdown` against a test URL returns Markdown.

## Integration note

Neither Paperless-ngx nor Hindsight calls an MCP server for ingestion out of the box.
This repo stands up the **service**; wiring it into each pipeline (a Paperless
pre-consume step, or an n8n / Hindsight preprocessing flow) is a separate task.

## Credits

MarkItDown is © Microsoft, MIT-licensed. This repo only packages it for Unraid.
