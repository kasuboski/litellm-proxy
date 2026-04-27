#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v sops &>/dev/null; then
  echo "ERROR: sops is not installed. Install it with: nix shell nixpkgs#sops or nix develop" >&2
  exit 1
fi

if ! command -v litellm &>/dev/null; then
  echo "ERROR: litellm is not installed. Install it via nix develop or pip install litellm[proxy]" >&2
  exit 1
fi

if [ ! -f litellm_config.enc.yaml ]; then
  echo "ERROR: litellm_config.enc.yaml not found. Create and encrypt the config first:" >&2
  echo "  sops -e litellm_config.yaml > litellm_config.enc.yaml" >&2
  exit 1
fi

# Add local langfuse 2.x to Python path (installed by nix develop shellHook)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
export PYTHONPATH="$SCRIPT_DIR/.python-libs${PYTHONPATH:+:$PYTHONPATH}"

# Decrypt to a regular temp file (sops exec-file uses a FIFO which litellm can't seek in)
CONFIG=$(mktemp /tmp/litellm_config.XXXXXX.yaml)
trap 'rm -f "$CONFIG"' EXIT

sops -d litellm_config.enc.yaml > "$CONFIG"

# Extract langfuse env vars from the decrypted config and export them
# litellm reads these from os.environ, not from config
eval "$(python3 -c "
import yaml, sys
with open('$CONFIG') as f:
    c = yaml.safe_load(f)
env = c.get('litellm_settings', {}).get('environment_variables', {})
for k, v in env.items():
    print(f'export {k}={v!r}')
")"

litellm --config "$CONFIG"
