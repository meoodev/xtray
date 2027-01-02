#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENDOR_DIR="${ROOT_DIR}/.vendor"
MODELS_BASE="${HOME}/Library/Application Support/xtray/models"

mkdir -p "${VENDOR_DIR}" "${MODELS_BASE}/tinyasr" "${MODELS_BASE}/tinytranslate"

clone_or_update() {
    local repo_url="$1"
    local dest="$2"
    if [ -d "${dest}/.git" ]; then
        echo "Updating ${dest}..."
        git -C "${dest}" pull --ff-only
    else
        echo "Cloning ${repo_url} -> ${dest}..."
        git clone --depth 1 "${repo_url}" "${dest}"
    fi
}

clone_or_update "https://github.com/dkaraush/tinyasr.git" "${VENDOR_DIR}/tinyasr"
clone_or_update "https://github.com/dkaraush/tinytranslate.git" "${VENDOR_DIR}/tinytranslate"

echo "Building tinyasr CLI wrapper..."
cargo build --release --manifest-path "${ROOT_DIR}/native/xtray-tinyasr-cli/Cargo.toml"
cp "${ROOT_DIR}/native/xtray-tinyasr-cli/target/release/tinyasr" "${MODELS_BASE}/tinyasr/tinyasr"
chmod +x "${MODELS_BASE}/tinyasr/tinyasr"

echo "Building tinytranslate CLI wrapper..."
cargo build --release --manifest-path "${ROOT_DIR}/native/xtray-tinytranslate-cli/Cargo.toml"
cp "${ROOT_DIR}/native/xtray-tinytranslate-cli/target/release/tinytranslate" "${MODELS_BASE}/tinytranslate/tinytranslate"
chmod +x "${MODELS_BASE}/tinytranslate/tinytranslate"

echo "Done! Installed wrappers into:"
echo "  ${MODELS_BASE}/tinyasr/tinyasr"
echo "  ${MODELS_BASE}/tinytranslate/tinytranslate"
