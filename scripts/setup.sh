#!/usr/bin/env bash
set -euo pipefail

# Bootstrap sibling Armada repositories into the current workspace root.
# Note: All AFDudley/* repos use `integrated` as the canonical branch going forward.

ARMADA_POC_URL="${ARMADA_POC_URL:-https://github.com/ship-armada/armada-poc.git}"
ARMADA_POC_BRANCH="${ARMADA_POC_BRANCH:-}"

ARMADA_LEAN_URL="${ARMADA_LEAN_URL:-https://github.com/AFDudley/armada-lean.git}"
ARMADA_LEAN_BRANCH="${ARMADA_LEAN_BRANCH:-integrated}"

ARMADA_CHARTER_URL="${ARMADA_CHARTER_URL:-https://github.com/AFDudley/armada-charter.git}"
ARMADA_CHARTER_BRANCH="${ARMADA_CHARTER_BRANCH:-integrated}"

ARMADA_LACONIC_MONO_URL="${ARMADA_LACONIC_MONO_URL:-https://github.com/AFDudley/armada-laconic-mono.git}"
ARMADA_LACONIC_MONO_BRANCH="${ARMADA_LACONIC_MONO_BRANCH:-integrated}"

ARMADA_NITRO_URL="${ARMADA_NITRO_URL:-https://github.com/AFDudley/armada-nitro.git}"
ARMADA_NITRO_BRANCH="${ARMADA_NITRO_BRANCH:-integrated}"

ARMADA_CLIENT_URL="${ARMADA_CLIENT_URL:-https://github.com/AFDudley/armada-client.git}"
ARMADA_CLIENT_BRANCH="${ARMADA_CLIENT_BRANCH:-integrated}"

clone_or_note() {
  local dir="$1"
  local url="$2"
  local branch="$3"
  local recursive="${4:-false}"

  if [ -d "$dir/.git" ]; then
    local cur
    cur="$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null || echo unknown)"
    echo "[skip] $dir already exists (branch: $cur)"
    return
  fi

  echo "[clone] $dir <- $url ${branch:+(branch: $branch)}"
  local args=()
  if [ "$recursive" = "true" ]; then
    args+=(--recursive)
  fi
  if [ -n "$branch" ]; then
    args+=(-b "$branch")
  fi
  git clone "${args[@]}" "$url" "$dir"
}

clone_or_note "armada-poc"          "$ARMADA_POC_URL"          "$ARMADA_POC_BRANCH"          "false"
clone_or_note "armada-lean"         "$ARMADA_LEAN_URL"         "$ARMADA_LEAN_BRANCH"         "false"
clone_or_note "armada-charter"      "$ARMADA_CHARTER_URL"      "$ARMADA_CHARTER_BRANCH"      "false"
clone_or_note "armada-laconic-mono" "$ARMADA_LACONIC_MONO_URL" "$ARMADA_LACONIC_MONO_BRANCH" "false"
clone_or_note "armada-nitro"        "$ARMADA_NITRO_URL"        "$ARMADA_NITRO_BRANCH"        "true"
clone_or_note "armada-client"       "$ARMADA_CLIENT_URL"       "$ARMADA_CLIENT_BRANCH"       "false"

if [ -d "armada-nitro/.git" ]; then
  echo "[submodules] ensuring armada-nitro submodules are initialized..."
  git -C armada-nitro submodule update --init --recursive
fi

echo ""
echo "=== Toolchain Check ==="
for cmd in node npm forge anvil cargo python3 lean lake solc; do
  printf "  %-10s: " "$cmd"
  command -v "$cmd" 2>/dev/null || echo "missing"
done

echo ""
echo "Done. Try:"
echo "  make test-poc        # Tier 1: armada-poc Hardhat tests"
echo "  make trace-charter   # Tier 2: armada-nitro CharterFullStack.t.sol -vvvv"
echo "  make build-client    # Tier 3: armada-client Rust daemon + apps/web"
