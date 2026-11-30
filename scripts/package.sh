#!/usr/bin/env bash
# Builds dist/atomic-steps.zip for uploading in the Claude apps (Customize > Skills > Upload a skill).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p dist
rm -f dist/atomic-steps.zip
(cd skills && zip -rqX ../dist/atomic-steps.zip atomic-steps)
echo "Built dist/atomic-steps.zip"
