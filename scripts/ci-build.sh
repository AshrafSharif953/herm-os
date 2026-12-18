#!/bin/bash
# Entry point used by .github/workflows/build-iso.yml inside the Debian trixie container.
set -euo pipefail
cd "$(dirname "$0")/.."
export HERM_VERSION="${HERM_VERSION:-0.1.0}"
export HERM_CODENAME="${HERM_CODENAME:-nawah}"
export HERM_INSTALLER="${HERM_INSTALLER:-live}"
export HERM_SRC="${HERM_SRC:-/herm-src}"

bash tests/check-repo.sh
bash scripts/build-iso.sh
