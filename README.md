# Armada & Nitro Workspace

A personal study and experimentation workspace bringing the seven Armada repositories together as sibling directories, with a ready-to-use Dev Container (**Node 22 + Foundry + Rust + Lean 4 + SQLite**) and `Makefile` shortcuts.

## Repositories

| Directory | Role | Branch |
|---|---|---|
| `armada-poc/` | Original Solidity `PrivacyPool`, legacy Circom circuits (`Transact.circom`), and Hardhat POC tests | `main` |
| `armada-circuits/` | Production Groth16 BN254 Circom circuits (`Transact`, `TransactOwned`, `Ledger`, game templates) and ceremony tooling | `integrated` |
| `armada-lean/` | Abstract Lean 4.35 + Mathlib protocol specs and security proofs | `integrated` |
| `armada-charter/` | Standalone Charter Lean 4.35 DSL (Mathlib-free) | `integrated` |
| `armada-laconic-mono/` | Charter contracts (`armada-sol/`), Blanc EVM bytecode proofs, and Lean tool subtrees | `integrated` |
| `armada-nitro/` | Vendored Charter settlement stack (`PoolSol`, `AdjudicatorSol`, `HubCustodianSol` w/ 2-of-3 FROST, `ConsensusAppSol`) + Foundry tests + PoS fixturenet | `integrated` |
| `armada-client/` | Production Lean 4 -> Rust client, standalone `armada-daemon`, `rust-watcher`, and browser/mobile UIs | `integrated` |

*(The seven repos are git-ignored here so each keeps its own clean Git history. All six `AFDudley/*` repos use `integrated` as their canonical branch.)*

## Quickstart

1. **Open in VS Code Dev Container**: installs Node 22, Rust 1.86, Foundry, Lean 4 via `elan`, and SQLite dev libs automatically.

2. **Clone all sibling repos:**
   ```bash
   make setup
   ```
3. **Run the first Nitro call trace:**
   ```bash
   make trace-charter
   ```

## Common Commands

```bash
make check-tools        # Verify node, forge, cargo, python3, elan, lean, lake, solc, etc.

# Tier 0: Lean 4.35 formal verification
make test-charter       # Build armada-charter (pure Lean 4.35, no Mathlib)
make test-client-lean   # Build armada-client Lean -> Rust core (no Mathlib)
make lean-cache         # Download prebuilt Mathlib cache for armada-lean
make test-lean          # Build armada-lean proofs and run scripts/check.sh
make test-mono          # Run armada-laconic-mono scripts/gate.sh

# Tier 1: armada-poc (Hardhat)
make test-poc           # PrivacyPool integration tests

# Tier 2: armada-nitro (Foundry; fastest loop for Nitro + Charter contracts)
make test-nitro         # Full Charter Foundry test suite
make trace-charter      # CharterFullStack.t.sol with -vvvv call traces
make trace-adjudicator  # AdjudicatorSol.t.sol (channels, disputes, guarantees)
make trace-pool         # PoolSol.t.sol (real Groth16 pairing checks)
make trace-frost        # HubCustodianSol.t.sol (2-of-3 FROST verification)

# Tier 3: armada-client (Rust daemon + web UI)
make build-client       # Build Rust crates + TypeScript packages
make test-client        # cargo test + npm run check
make run-daemon         # Start armada-daemon on http://127.0.0.1:8080
make run-web            # Serve apps/web on http://127.0.0.1:8090
```

> **Note:** Skip `armada-nitro`'s legacy Anvil stack and old pre-Charter compose jobs; use `make test-nitro` for fast local iteration, or the two Charter PoS gates (`armada-sol-scenario`, `armada-charter-lifecycle`) on a Docker host.

## Docs

- [`AGENTS.md`](AGENTS.md): Architecture overview, caveats, and workspace guidelines for AI agents.
- [`docs/PROTOCOL_MAP.md`](docs/PROTOCOL_MAP.md): File/line lookup index across all 4 protocol phases + Nitro, LaTeX notation table, and ECIES byte-packing reference.
