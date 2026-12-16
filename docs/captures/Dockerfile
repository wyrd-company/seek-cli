# VHS renders the terminal and uses FFmpeg to encode the recordings.
# scripts/docs/capture.sh builds this image with the tools the tapes run.
FROM ghcr.io/charmbracelet/vhs:v2.0.1@sha256:fa3ee7d3a83ff04336b62cb9071ba81ad6a8ef3f55942d15b3d3cc40252b961c
RUN apt-get update \
  && apt-get install -y --no-install-recommends nodejs curl jq ca-certificates \
  && rm -rf /var/lib/apt/lists/*
