#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
export UV_CACHE_DIR="${UV_CACHE_DIR:-/workspace/.cache/uv}"
render_dir=$(mktemp -d)
trap 'rm -rf "$render_dir"' EXIT

uv run --frozen --all-extras rendercv render resume/Zohaib_Aftab_CV.yaml \
  --output-folder "$render_dir" \
  --dont-generate-png --dont-generate-markdown --dont-generate-html

pdf=$(find "$render_dir" -maxdepth 1 -type f -name '*.pdf' -print -quit)
if [[ -z "$pdf" || ! -s "$pdf" ]] || [[ $(find "$render_dir" -maxdepth 1 -type f -name '*.pdf' | wc -l | tr -d ' ') -ne 1 ]]; then
  echo 'Expected one nonempty PDF from the latest YAML.' >&2
  exit 1
fi
mv "$pdf" resume/Zohaib_Aftab_CV.pdf

# Remove obsolete personal CV PDFs only after the replacement succeeds.
if [[ -d resume/rendercv_output ]]; then
  find resume/rendercv_output -type f -name '*.pdf' -delete
fi
