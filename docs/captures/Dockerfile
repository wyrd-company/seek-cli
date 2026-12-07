# VHS renders the terminal and uses FFmpeg to encode the recordings.
# scripts/docs/capture.sh builds this image with the tools the tapes run.
FROM ghcr.io/charmbracelet/vhs:v2.0.0@sha256:7aeb3b71e4bb872e0177b6945a622c252ee9ced46b7a0007ede1b96c557799ca
RUN apt-get update \
  && apt-get install -y --no-install-recommends nodejs curl jq ca-certificates \
  && rm -rf /var/lib/apt/lists/*
