# markitdown-mcp-unraid
# Microsoft MarkItDown MCP server (document -> Markdown), served over streamable HTTP
# so Paperless-ngx, Hindsight (and n8n glue) can call it on the LAN.
#
# SECURITY: markitdown-mcp has NO authentication, and its convert_to_markdown tool can
# read any file the container user can reach and fetch any network URL. Keep this
# container LAN-internal on a dedicated dockernet IP; never put it behind NPM or expose
# it publicly. Add host mounts only when file: URI access is actually needed, read-only.
FROM python:3.13-slim-trixie

# Native helpers used by some converters: ffmpeg (audio), exiftool (image / EXIF metadata)
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg libimage-exiftool-perl \
 && rm -rf /var/lib/apt/lists/*

ENV EXIFTOOL_PATH=/usr/bin/exiftool \
    FFMPEG_PATH=/usr/bin/ffmpeg \
    MARKITDOWN_ENABLE_PLUGINS=True \
    ORT_DISABLE_TELEMETRY=1

# markitdown[all] pulls every built-in converter (PDF, docx, xlsx, pptx, images, audio, html, ...)
RUN pip install --no-cache-dir "markitdown[all]" markitdown-mcp

EXPOSE 3001
WORKDIR /workdir
USER nobody:nogroup

# Bind 0.0.0.0 so the dockernet/published port is reachable; HTTP transport on :3001
# Endpoints: /mcp (streamable HTTP) and /sse (server-sent events)
ENTRYPOINT ["markitdown-mcp", "--http", "--host", "0.0.0.0", "--port", "3001"]
