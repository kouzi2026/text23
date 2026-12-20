#!/bin/sh
set -e

# Deploy the new-api web console to Cloudflare (free plan).
#
# Architecture:
#   - Web console built from web/ into web/dist (served by this Worker as
#     static assets on the free plan).
#   - worker.js proxies gateway API paths (/api, /v1, ...) to a running
#     new-api backend. Configure GATEWAY_URL in:
#     Workers -> text23 -> Settings -> Variables -> GATEWAY_URL
#
# Prerequisites: Bun available in the build environment (Cloudflare Workers
# Builds images ship bun; install it here if running locally without bun).
if ! command -v bun >/dev/null 2>&1; then
  echo "bun not found, installing..."
  npm install --no-save -g bun
fi

cd web
bun install --frozen-lockfile
VITE_REACT_APP_VERSION="$(cat ../VERSION)" DISABLE_ESLINT_PLUGIN='true' bun run build
cd ..

npx wrangler deploy
