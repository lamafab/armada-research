#!/usr/bin/env bash
# Runs after the devcontainer is created.
set -euo pipefail

echo "=== DevContainer Setup ==="

# 1. Install Foundry (forge / anvil / cast) if not already present
if [ ! -x "/home/node/.foundry/bin/forge" ]; then
  echo "Installing Foundry..."
  curl -L https://foundry.paradigm.xyz | bash
  /home/node/.foundry/bin/foundryup
fi
export PATH="/home/node/.foundry/bin:$PATH"

# 2. Install the pinned Lean 4 toolchain shared by all Armada Lean projects.
#    Note: We intentionally do NOT run `lake update` here because armada-lean
#    and armada-laconic-mono pin exact lake-manifest.json vintages. Fetch the
#    Mathlib precompiled cache on demand via `make lean-cache`.
TOOLCHAIN="leanprover/lean4:v4.35.0"
for candidate in armada-charter/lean-toolchain armada-lean/lean-toolchain armada-client/lean-toolchain; do
  if [ -f "$candidate" ]; then
    TOOLCHAIN="$(tr -d '[:space:]' < "$candidate")"
    break
  fi
done

if command -v elan >/dev/null 2>&1; then
  echo "Installing Lean toolchain: $TOOLCHAIN"
  elan default "$TOOLCHAIN"
else
  echo "WARNING: elan not found on PATH; rebuild devcontainer to install it."
fi

# 3. Ensure workspace scripts are executable
chmod +x scripts/setup.sh

echo ""
echo "=== Setup Complete ==="
echo "Node version : $(node --version)"
echo "Forge version: $(forge --version | head -n 1)"
echo "Rust version : $(rustc --version 2>/dev/null || echo 'not installed')"
echo "Lean version : $(lean --version 2>/dev/null || echo 'not installed')"
echo "Lake version : $(lake --version 2>/dev/null || echo 'not installed')"
