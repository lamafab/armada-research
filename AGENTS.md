# AGENTS.md: Armada & Nitro Study / Experimentation Workspace

## 1. Workspace Purpose & User Intention

This umbrella repository is a **personal R&D, study, and experimentation workspace** for understanding and testing the Armada shielded-pool + Nitro state-channel stack end to end.

Typical work here includes:
- Studying how formal Lean specifications, Charter DSL compilation, cryptography, circuits, Solidity contracts, and the Rust/TS clients fit together across all seven repositories.
- Building and refining architecture diagrams and protocol notes (see [`docs/PROTOCOL_MAP.md`](docs/PROTOCOL_MAP.md)).
- Running fast local tests, inspecting Foundry `-vvvv` call traces, and prototyping changes (e.g., custom Nitro `appDefinition` contracts or test scenarios).
- Running the local `armada-client` Rust daemon and web UI to observe wallet, watchtower, and relayer behavior.

This is **not** a single-repo PR workspace for upstream changes unless the user explicitly asks to prepare a patch inside one of the sibling repos.

---

## 2. Repository Layout (Sibling Checkouts)

All seven upstream repos are kept as **sibling directories** inside this workspace (ignored by this umbrella repo's `.gitignore` so each repo maintains its own clean Git history):

```text
<workspace-root>/
├── AGENTS.md                 # This file
├── Makefile                  # Fast test/trace/daemon shortcuts
├── .devcontainer/            # Node 22 + Foundry + Rust + Lean 4 (elan) + SQLite devcontainer
├── scripts/setup.sh          # Clones/initializes the sibling repos
├── docs/PROTOCOL_MAP.md      # Deep file/line lookup index, LaTeX notation, ECIES layout
├── armada-poc/               # Original Solidity/Hardhat privacy pool + legacy Circom circuits + TS POC SDK
├── armada-circuits/          # Production Groth16 BN254 Circom circuits (Transact, TransactOwned, Ledger, games; branch: integrated)
├── armada-lean/              # Abstract Lean 4.35 + Mathlib protocol specs & security proofs (branch: integrated)
├── armada-charter/           # Standalone Charter Lean 4.35 DSL (Mathlib-free; branch: integrated)
├── armada-laconic-mono/      # Charter contracts (armada-sol/), Blanc bytecode proofs & Lean tool subtrees (branch: integrated)
├── armada-nitro/             # Vendored Charter settlement stack + Nitro channels + live PoS fixturenet (branch: integrated)
└── armada-client/            # Production Lean 4 -> Rust client, daemon, rust-watcher, web & mobile (branch: integrated)
```

### Canonical Branch Convention (`integrated`)
> **Important:** Per the Armada author, **`integrated`** is the canonical branch going forward across all six `AFDudley/*` repositories (not `main`). Keep them on `integrated` unless explicitly told otherwise.
>
> - `armada-poc`: `https://github.com/ship-armada/armada-poc.git` (`main`)
> - `armada-circuits`: `https://github.com/AFDudley/armada-circuits.git` (`-b integrated`)
> - `armada-lean`: `https://github.com/AFDudley/armada-lean.git` (`-b integrated`)
> - `armada-charter`: `https://github.com/AFDudley/armada-charter.git` (`-b integrated`)
> - `armada-laconic-mono`: `https://github.com/AFDudley/armada-laconic-mono.git` (`-b integrated`; note: standalone `armada-sol` is not public yet, and its contracts live in `armada-laconic-mono/armada-sol/`)
> - `armada-nitro`: `https://github.com/AFDudley/armada-nitro.git` (`-b integrated`, with `--recursive` submodules)
> - `armada-client`: `https://github.com/AFDudley/armada-client.git` (`-b integrated`)

---

## 3. What Each Repo Does & How They Work Together

```text
  armada-poc (original Solidity/Hardhat POC + legacy Circom circuits)
       │  legacy PrivacyPool & reference Transact.circom
       ▼
  armada-circuits (production Groth16 BN254 Circom circuits + ceremony scripts)
       │  Transact.circom + TransactOwned.circom (contract-owned notes) + Ledger / game circuits
       ▼
  armada-lean (abstract Lean 4.35 + Mathlib protocol specs & security proofs)
       │  ┌── armada-charter (standalone Mathlib-free Charter DSL; synced as subtree)
       ▼  ▼
  armada-laconic-mono (armada-charter + blanc + lean-temper + lean-mend + armada-sol/)
       │  compiles Charter contracts -> armada-sol/out/*.sol + Blanc EVM bytecode proofs
       ▼
  armada-nitro (vendored Charter contracts + Nitro channels + live PoS fixturenet)
       │  deploys PoolSol + Groth16Verifier + AdjudicatorSol + HubCustodianSol + ConsensusAppSol
       │  alongside real USDC, Aave v3 (waUSDC), Lido; emits deployment manifest
       ▼
  armada-client (production Rust/Web/Mobile client + rust-watcher + optional relayer)
          consumes armada-nitro's manifest & ABIs + circuit artifacts; compiles Lean 4.35 -> Rust core
```

### `armada-poc/`: Original Shielded Pool, Circuits & POC Tooling
- **On-chain (`contracts/privacy-pool/`):** Modular `PrivacyPool` router (holds all storage via `PrivacyPoolStorage` and all pooled ERC-20 balances) delegating via `onlyDelegatecall` to `ShieldModule`, `TransactModule`, `MerkleModule`, and `VerifierModule`.
- **Periphery & yield (`contracts/`):** `ArmadaYieldAdapter` (direct on-chain `lendAndShield`/`redeemAndShield` via `adaptContract`/`adaptParams` + fee-exempt privileged re-shielding), `GaslessShieldWrapper` (EIP-2612 permit + EIP-712 `ShieldIntent`), `ArmadaFeeModule`, governance, and crowdfund.
- **Circuits (`armada-circuits/src/operations/Transact.circom`):** Legacy copy of the Groth16 BN254 `Transact` circuit (superseded for active Nitro/owned development by the standalone `armada-circuits/` repo).
- **TS POC glue (`lib/sdk/`, `relayer/`):** Wrapper around `@railgun-community/engine` and `@armada/sdk` plus local POC relayer.

### `armada-circuits/`: Production Groth16 BN254 Circuits & Ceremony Tooling
- **Pool circuits (`src/operations/`):** `Transact.circom` (plain shielded spends proving note ownership, depth-16 Poseidon Merkle inclusion, nullifier derivation, `< 2^120` value conservation, distinct inputs, and BabyJubJub EdDSA authorization) and `TransactOwned.circom` (contract-owned note spends replacing `mpk`/EdDSA with `ownerField = uint256(uint160(owner))` and `transcriptHash`, used by `PoolSol.transactOwned` and `AdjudicatorSol`).
- **Additional circuits (`src/operations/`, `src/lib/`):** Hidden-balance `Ledger.circom`, reusable `merkle.circom`, `game-template.circom`, and `Battleship.circom`, with per-shape entry points under `src/main/` (including `*_owned.circom` shapes).
- **Build, test & ceremony (`scripts/`, `tests/`, `docs/`):** Deterministic compilation (`npm run compile`), dev ptau/zkey setup (`npm run setup:dev`, unsafe for production), differential/negative tests (`npm test`), and trusted-setup ceremony scripts (`scripts/ceremony/`).

### `armada-lean/`: Abstract Lean 4.35 Protocol Specifications & Proofs
- **Layout-free security model (`ArmadaLean/`):** Symbolic Dolev-Yao Poseidon/Keccak model (`Poseidon.lean`), `Transact`/`TransactOwned` circuit soundness (`RangeCheck`, `ValueConservation`, `Nullifier`, `Merkle`), shielded-pool custody and nullifier safety (`Pool.lean`, `PoolOwned.lean`, `PoolSafety.lean`, `Fee.lean`), yield vault rounding bounds (`Yield/Vault.lean`), FROST-only `HubCustodian.lean`, ForceMove/Nitro/SATP channels (`Nitro/Safety.lean`, `Nitro/Liveness.lean`), and the composed note-native adjudicator (`ArmadaNitro.lean`).
- **Scope boundary:** New Laconic/Nitro Hub contracts (L2/slashing/naming) are authored directly in Mathlib-free Charter rather than extending `armada-lean`.

### `armada-charter/`: Standalone Charter Lean 4.35 DSL
- **Three declarations (`Charter/`):** `machine` (proof-carrying state machine), `contract` (abstract Solidity in the `Contract` monad -> `SolAst`), and `implements ... via` (refinement obligation between a contract and a machine).
- **Pure Lean 4.35 (no Mathlib):** Domain-agnostic and fast to inspect/build in isolation; synced into `armada-laconic-mono/armada-charter/` via `git subtree`.

### `armada-laconic-mono/`: Verification & Charter-to-Solidity Compiler Monorepo
- **Coordinates 5 Lean `v4.35.0` projects:** git subtrees `armada-charter/`, `blanc/` (EVM bytecode refinement over `jaune`), `lean-temper/` (type-doctrine codemod), `lean-mend/` (toolchain upgrade repair), plus native `armada-sol/`.
- **`armada-sol/`:** Contains all 10 Charter contract/machine specs (`Pool`, `HubCustodian`, `ConsensusApp`, `Adjudicator`, `BondApp`, `NameApp`, `RootChain`, `DailyAggregator`, `SlashingArbiter`, `AuthorityAuction`), gluing proofs to `armada-lean`, Blanc bytecode certificates (`ArmadaSol/Bytecode/` + `BlancSolc/`), and emitted Solidity (`armada-sol/out/*.sol`) that gets vendored into `armada-nitro/env/armada-sol/` with SHA-256 provenance.
- **Note on standalone `armada-sol`:** A standalone `armada-sol` repo is not public yet; on `integrated`, `armada-laconic-mono/armada-sol/` is the active source of truth.

### `armada-nitro/`: Next-Gen Charter Contracts, Nitro State Channels & PoS Fixturenet
- **Charter cutover (`env/armada-sol/`):** As of `8eb62267e9` / `20261211-RC`, active contracts are Charter-compiled Solidity (from Lean):
  - **`PoolSol.sol` + `Groth16Verifier.sol`:** Supersedes `PrivacyPool` for the Nitro stack. Same core Poseidon/Merkle/nullifier model, plus **contract-owned spends** (`transactOwned` with `1x1_owned`, `1x2_owned`, `2x1_owned` keys and `ownedNullifierOf`) so `AdjudicatorSol` itself can hold, merge, split, and reclaim shielded collateral notes.
  - **`AdjudicatorSol.sol`:** Ethereum L1 state-channel escrow & dispute adjudicator (go-nitro / ForceMove lineage) extended with:
    - `depositFromNote` (funds channels directly from shielded notes via `adaptContract`/`adaptParams = depositBinding(channelId, expectedHeld)`),
    - `AllocationType.SHIELD = 3` (settles channel exits straight back into `PoolSol.shield`),
    - EIP-1271 contract participants (100k-gas `isValidSignature` check).
  - **`HubCustodianSol.sol`:** 2-of-3 FROST (threshold Schnorr on secp256k1) smart wallet acting as the hub's channel participant (`isValidSignature`) and executing L1 DeFi calls (`execute` → Aave v3 `waUSDC`, `rotateGroupKey`) with no single hot key or delegate key.
  - **`appDefinition` plugins:** Stateless per-channel rule-checkers pinned in `FixedPart.appDefinition` and queried via `staticcall` to `stateIsSupported(...)`:
    - `ConsensusAppSol.sol` (live E2E; unanimous signatures, used for payment & yield channels),
    - `BondAppSol.sol` (operator bond with unilateral slash/retirement exits; vendored, not yet E2E),
    - `NameAppSol.sol` (decentralized naming with `appData` + sequential turns; vendored, not yet E2E).
- **Fixturenet (`env/reconciler/`, `stack/`):** Real local Ethereum PoS devnet (Geth + Lighthouse + Circle USDC + Aave v3 `waUSDC` + Lido) that writes the deployment manifest consumed by `armada-client`. Note: `armada-nitro` is **not** its own L1 chain; it deploys contracts onto Ethereum and uses a local Ethereum PoS network for E2E testing.

### `armada-client/`: Production Client Suite, Watchtower & Relayer
- **Architecture:** Formally verified Lean 4.35 → `#![no_std]` Rust core (`crates/core-model`), audited Rust crypto (`crates/armada-crypto`, `packages/rust-core`, byte-compatible with `@railgun-community/engine@9.6.0` and `@armada/sdk`), standalone Linux daemon (`crates/daemon`, SQLite WAL, zero Node in production), browser UI (`apps/web`), and Expo mobile apps (`apps/consumer`, `apps/institutional`).
- **Role with `armada-nitro`:** Consumes `armada-nitro`'s deployment manifest and ABIs, manages Nitro channel state machines, submits `transact` and `depositFromNote` (relayer disabled by default, enabled via `--enable-relayer`), and runs `rust-watcher`, the automated watchtower that detects on-chain `challenge` events on `AdjudicatorSol` and submits `checkpoint` responses.

---

## 4. Core Protocol Mental Model

### Shielded Pool (4 Phases, shared by `PrivacyPool` and `PoolSol`)
1. **Keys (Client):** BIP-39 seed → two hardened BIP-32 paths: spending keypair `(sk_s, pk_s)` (BabyJubJub EdDSA) and viewing keypair `(sk_v, pk_v)` (Ed25519/X25519). Then `nk = Poseidon(sk_v)`, `mpk = Poseidon(A_x, A_y, nk)`, and `0zk` address = `(mpk, pk_v)`. `nk` is derived from `sk_v` so view-only wallets can detect spent notes without holding `sk_s`.
2. **Shield (Client → On-Chain):** Sender derives `sk_sh` (from EOA signing `"RAILGUN_SHIELD"`), samples 128-bit `random`, computes `npk = Poseidon(mpk, random)`, and ECIES-encrypts `random` (AES-256-GCM under `ECDH(sk_sh, pk_v)`) + `pk_v` (AES-256-CTR under `sk_sh`, fitting cleanly into `bytes32[3]`). On-chain `shield()` deducts the fee (`netValue = gross - fee`), hashes `commitment = Poseidon(npk, tokenID, netValue)`, inserts the leaf into the depth-16 Poseidon Merkle tree, and records `merkleRoot` in `rootHistory`.
3. **Spend Proof (Client → `Transact.circom`):** Proves privately: (a) re-derivation `mpk → npk → commitment` (forcing the real `nk`), (b) **note inclusion** (`commitment ∈ merkleRoot`), (c) deterministic `nullifier = Poseidon(nk, leafIndex)` + distinct input leaf indices, (d) output commitments + value conservation (`Σ in == Σ out`, each `< 2^120`), and (e) EdDSA signature over `Poseidon(merkleRoot, boundParamsHash, ...nullifiers, ...commitmentsOut)`.
4. **On-Chain Execution (`transact`):** Validates `merkleRoot ∈ rootHistory` (historical roots stay valid), verifies Groth16 proof, enforces **nullifier exclusion in Solidity** (`require(!nullifiers[tree][nf])` and marks spent *before* any transfers), pays unshields (free), and inserts new shielded output commitments into the Merkle tree (updating `rootHistory`).

### Nitro State-Channel Layer (`armada-nitro`)
- Existing DeFi contracts (USDC, Aave v3, Lido) are **untouched**; `HubCustodianSol` calls Aave on L1 like a normal smart wallet while `AdjudicatorSol` escrows channel collateral.
- Flow: `PoolSol.shield` → `AdjudicatorSol.depositFromNote` (via `adaptContract`/`adaptParams`) → off-chain mutually signed states (User ECDSA + Hub 2-of-3 FROST EIP-1271) → happy-path `conclude` + `transfer` (`AllocationType.SHIELD` back into `PoolSol`) or dispute `challenge` + watchtower `checkpoint`.

For exact file/line pointers, LaTeX notation, and ECIES byte packing, see [`docs/PROTOCOL_MAP.md`](docs/PROTOCOL_MAP.md).

---

## 5. Testing Tiers & Quick Commands

Use the root [`Makefile`](Makefile) shortcuts or run directly inside each sibling repo:

| Tier | Scope | Requirements | Command |
|---|---|---|---|
| **Tier 0** *(Lean proofs)* | `armada-charter`, `armada-client/lean` (Mathlib-free); `armada-lean`, `armada-laconic-mono` (Mathlib) | `elan` / Lean `v4.35.0` (in devcontainer after rebuild) | `make test-charter` / `make test-client-lean` / `make lean-cache && make test-lean` / `make test-mono` |
| **Tier 1** | `armada-poc` `PrivacyPool`, Groth16 proofs, `ArmadaYieldAdapter`, fees | Node 22 (in devcontainer) | `make test-poc` |
| **Tier 2** *(best for Nitro)* | `armada-nitro` Charter contracts (`PoolSol`, `AdjudicatorSol`, `HubCustodianSol`, `ConsensusAppSol`, `BondAppSol`, `NameAppSol`) | Foundry (`forge`, in devcontainer) | `make test-nitro` / `make trace-charter` |
| **Tier 3** | `armada-client` Rust state machine, SQLite daemon, watchtower, relayer, `apps/web` UI | Rust 1.86+ + SQLite (in devcontainer) | `make build-client` / `make test-client` / `make run-daemon` + `make run-web` |
| **Tier 4** | Full live PoS Ethereum fixturenet (real Geth + Lighthouse + Aave/USDC + real Groth16 + real 2-of-3 FROST) | Linux host with Docker + `laconic-so` + RAM (`tmpfs`) | `fixturenet-base-build` → `fixturenet-new` → `armada-sol-scenario` & `armada-charter-lifecycle` |

---

## 6. Known Traps, Broken Harnesses & Dev-Only Caveats

Consult `armada-nitro/docs/FEATURE_TEST_STATUS.md` before trusting any script in `armada-nitro/`:
- **Do NOT use legacy pre-Charter harnesses in `armada-nitro/`:** `stack/stacks/armada-nitro` (Anvil stack), 11 legacy compose jobs (`armada-nitro-e2e`, `armada-custodian-e2e`, `armada-watchtower-scenario`, `R2-*`, etc.), 3 gate helpers, and 18 old check scripts still reference deleted pre-Charter Solidity contracts and fail if run. Use `forge test` on `armada-nitro/test/*Sol.t.sol` (Tier 2) or the two Charter PoS gates (`armada-sol-scenario`, `armada-charter-lifecycle`).
- **`cerc-armada-nitro-env/build.sh`:** Requires `ARMADA_CIRCUITS_OWNED_DIR` to be overridden (e.g. pointing to the sibling `armada-circuits/` checkout) if building the fixturenet env container.
- **Dev/testnet-only security caveats:**
  1. `Groth16Verifier.sol` (BN254) is strictly dev/testnet-only pending the post-quantum STARK swap.
  2. `armada-nitro/tools/frost-signer/src/lib.rs` uses a hardcoded Round-1 nonce seed (`0x6e69_7472_6f72_6169`), which is safe for deterministic fixtures only and **never** for production keys.
  3. `PoolSol.sol` intentionally reverts on `UnshieldType.redirect` (cross-chain CCTP is deferred).
  4. `SlashingArbiterSol.verifyEquivocation` does not yet enforce matching `height` or `chainConfigHash`.
- **Untested E2E on Charter:** The 6 vendored L2/slashing/naming contracts (`RootChainSol`, `DailyAggregatorSol`, `SlashingArbiterSol`, `BondAppSol`, `NameAppSol`, `AuthorityAuctionSol`), multi-asset (`USDC` + `waUSDC`) / `wstETH` channels, adversarial watchtower edge cases, and MetaLeX E2E only have isolated Foundry/stub tests so far.

---

## 7. Guidelines for Agents Working in This Workspace

1. **Check the repo boundary before editing:** When editing inside `armada-poc/`, `armada-circuits/`, `armada-lean/`, `armada-charter/`, `armada-laconic-mono/`, `armada-nitro/`, or `armada-client/`, read and respect that repo's own `AGENTS.md` / `CLAUDE.md` (note: `armada-circuits`, `armada-lean`, `armada-charter`, and `armada-laconic-mono` operate under exophial doctrine in `.claude/doctrine/`). Never edit vendored Solidity files directly in `armada-nitro/env/armada-sol/` if preparing upstream changes; edit their Charter sources in `armada-laconic-mono/armada-sol/`. Never commit or push upstream without explicit user confirmation.
2. **Use Foundry `-vvvv` traces for Nitro exploration:** Prefer running targeted tests in `armada-nitro/test/*Sol.t.sol` (e.g. `make trace-charter`) to verify exact contract interactions instead of guessing.
3. **Keep `AGENTS.md` concise:** Put detailed symbol tables, file/line indices, and diagram specs in `docs/PROTOCOL_MAP.md` rather than bloating this root file.
4. **No em-dashes:** Avoid em-dashes (`U+2014`) in repo docs, comments, and prose; use colons, semicolons, commas, parentheses, or plain hyphens instead.
