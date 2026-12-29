# Protocol Reference & Lookup Map

Companion reference to [`../AGENTS.md`](../AGENTS.md) for architecture diagrams, LaTeX notation, and line-level code lookups across the sibling repositories (`armada-poc/`, `armada-lean/`, `armada-charter/`, `armada-laconic-mono/`, `armada-nitro/`, `armada-client/`).

---

## 1. File & Line Lookup Index (4 Phases + Nitro)

### Phase 1: Key & Address Construction (Client)
- **Wallet wrapper & key export (`createWallet`, `getWalletKeys`, `decodeAddress`):** `armada-poc/lib/sdk/wallet.ts:L80-L157`
- **BIP-32 hardened derivation paths (`m/44'/1984'/0'/0'/{i}'` spend, `m/420'/1984'/0'/0'/{i}'` view):** `armada-poc/node_modules/@railgun-community/engine/dist/key-derivation/wallet-node.js:L16-L36`
- **`nullifyingKey` & `masterPublicKey` derivation:** `armada-poc/node_modules/@railgun-community/engine/dist/wallet/abstract-wallet.js:L73-L77`
- **`masterPublicKey = Poseidon(spendingPubKey.x, spendingPubKey.y, nullifyingKey)`:** `armada-poc/node_modules/@railgun-community/engine/dist/key-derivation/wallet-node.js:L80-L82`

### Phase 2: Shield / Note Creation (Client → On-Chain)
- **`shieldPrivateKey` derivation (`RAILGUN_SHIELD`):** `armada-poc/lib/sdk/shield.ts:L42-L71`
- **Client request builder (`createShieldRequest`):** `armada-poc/lib/sdk/shield.ts:L91-L119`
- **`npk = Poseidon(masterPublicKey, random)` & ECIES serialization (ECDH + AES-GCM/CTR):** `armada-poc/node_modules/@railgun-community/engine/dist/note/shield-note.js:L34-L87`
- **AES-256-GCM & AES-256-CTR helpers:** `armada-poc/node_modules/@railgun-community/engine/dist/utils/encryption/aes.js:L15-L120`
- **Router entry point (`shield`):** `armada-poc/contracts/privacy-pool/PrivacyPool.sol:L117-L119`
- **Shield execution (`shield`):** `armada-poc/contracts/privacy-pool/modules/ShieldModule.sol:L43-L79`
- **Token pull & 3-way fee deduction (`_transferTokenIn`):** `armada-poc/contracts/privacy-pool/modules/ShieldModule.sol:L146-L231`
- **Leaf hash `Poseidon(npk, tokenID, netValue)` (`_hashCommitment` / `_getTokenID`):** `armada-poc/contracts/privacy-pool/modules/ShieldModule.sol:L262-L280`
- **Merkle leaf insertion & `rootHistory` update (`insertLeaves`):** `armada-poc/contracts/privacy-pool/modules/MerkleModule.sol:L52-L120`

### Phase 3: Spend / Transfer Proof (Client → ZK Circuit)
- **Client proof generation entry point:** `armada-poc/lib/sdk/prover.ts:L196-L231`
- **Circuit public & private signals:** `armada-poc/armada-circuits/src/operations/Transact.circom:L35-L56`
- **Re-deriving `mpk` → `npk` → `commitment`:** `armada-poc/armada-circuits/src/operations/Transact.circom:L62-L84`
- **In-circuit note inclusion (Merkle proof):** `armada-poc/armada-circuits/src/operations/Transact.circom:L86-L93`
- **Nullifier derivation (`Poseidon(nullifyingKey, leafIndex)`):** `armada-poc/armada-circuits/src/operations/Transact.circom:L95-L98`
- **Output commitments, value conservation (`< 2^120`), & distinct inputs:** `armada-poc/armada-circuits/src/operations/Transact.circom:L101-L160`
- **EdDSA signature over `Poseidon(merkleRoot, boundParamsHash, ...nullifiers, ...commitmentsOut)`:** `armada-poc/armada-circuits/src/operations/Transact.circom:L162-L185`

### Phase 4: On-Chain Execution & State Updates
- **Router entry point (`transact`):** `armada-poc/contracts/privacy-pool/PrivacyPool.sol:L125-L127`
- **Batch orchestration (validate/nullify pass → unshield pass → `insertLeaves`):** `armada-poc/contracts/privacy-pool/modules/TransactModule.sol:L36-L92`
- **Validation (`adaptContract`, `chainID`, `rootHistory`, unshield hash `NORMAL`/`REDIRECT`, `verify`):** `armada-poc/contracts/privacy-pool/modules/TransactModule.sol:L109-L185`
- **Groth16 verification & public-input packing (`verify`):** `armada-poc/contracts/privacy-pool/PrivacyPool.sol:L295-L327`
- **On-chain nullifier exclusion check & marking (`_accumulateAndNullify`):** `armada-poc/contracts/privacy-pool/modules/TransactModule.sol:L199-L226`
- **Unshield ERC-20 payout (`_transferTokenOut`):** `armada-poc/contracts/privacy-pool/modules/TransactModule.sol:L233-L256`

### Shared State, Structs & `armada-poc` Extensions
- **Persistent storage (`merkleRoot`, `rootHistory`, `nullifiers`, `verificationKeys`):** `armada-poc/contracts/privacy-pool/storage/PrivacyPoolStorage.sol:L110-L150`
- **ABI structs (`CommitmentPreimage`, `ShieldRequest`, `BoundParams`, `Transaction`):** `armada-poc/contracts/privacy-pool/types/PoolTypes.sol:L68-L125`
- **Direct yield adapter (`lendAndShield` & `redeemAndShield`):** `armada-poc/contracts/yield/ArmadaYieldAdapter.sol:L178-L338`
- **Gasless relayed shield (`EIP-2612` + `EIP-712`):** `armada-poc/contracts/GaslessShieldWrapper.sol:L16-L89`

### Formal Verification & Charter Layer (`armada-lean`, `armada-charter`, `armada-laconic-mono`)
- **Abstract shielded-pool & circuit proofs (`armada-lean`):**
  - Root module & theorem index: `armada-lean/ArmadaLean.lean`, `armada-lean/README.md`
  - Symbolic Poseidon/Keccak & field math: `armada-lean/ArmadaLean/Poseidon.lean`, `armada-lean/ArmadaLean/Field.lean`
  - Circuit soundness (`Transact` & `TransactOwned`): `armada-lean/ArmadaLean/RangeCheck.lean`, `armada-lean/ArmadaLean/ValueConservation.lean`, `armada-lean/ArmadaLean/Nullifier.lean`, `armada-lean/ArmadaLean/Merkle.lean`, `armada-lean/ArmadaLean/Transact.lean`, `armada-lean/ArmadaLean/TransactOwned.lean`
  - Pool safety, owned notes, fee & yield vault: `armada-lean/ArmadaLean/Pool.lean`, `armada-lean/ArmadaLean/PoolOwned.lean`, `armada-lean/ArmadaLean/PoolSafety.lean`, `armada-lean/ArmadaLean/Fee.lean`, `armada-lean/ArmadaLean/Yield/Vault.lean`
  - Nitro channels, FROST custodian & composed adjudicator: `armada-lean/ArmadaLean/Nitro/Adjudicator.lean`, `armada-lean/ArmadaLean/Nitro/Safety.lean`, `armada-lean/ArmadaLean/Nitro/Liveness.lean`, `armada-lean/ArmadaLean/HubCustodian.lean`, `armada-lean/ArmadaLean/ArmadaNitro.lean`
- **Charter Lean 4 DSL (`armada-charter`, synced into `armada-laconic-mono/armada-charter/`):**
  - `Contract` monad, `SolAst` printer, `contract`/`machine`/`implements ... via` commands: `armada-charter/Charter/Contract.lean`, `armada-charter/Charter/Sol.lean`, `armada-charter/Charter/Command.lean`, `armada-charter/Charter/Machine.lean`, `armada-charter/Charter/Implements.lean`
- **Concrete Charter contracts, gluing refinements & Blanc bytecode proofs (`armada-laconic-mono/armada-sol/`):**
  - Shielded pool: `armada-laconic-mono/armada-sol/ArmadaSol/PoolContract.lean`, `PoolMachine.lean`, `PoolInvariant.lean`, `PoolGlue.lean`, `Bytecode/Pool/`
  - FROST hub custodian: `armada-laconic-mono/armada-sol/ArmadaSol/HubCustodianContract.lean`, `HubCustodianMachine.lean`, `HubCustodianGlue.lean`, `Bytecode/HubCustodian/`
  - ConsensusApp & Adjudicator: `armada-laconic-mono/armada-sol/ArmadaSol/ConsensusAppContract.lean`, `AdjudicatorContract.lean`, `AdjudicatorMachine.lean`, `AdjudicatorGlue.lean`, `Bytecode/Adjudicator/`
  - Additional L2 / app contracts (Mathlib-free Charter): `armada-laconic-mono/armada-sol/ArmadaSol/{BondApp,NameApp,RootChain,DailyAggregator,SlashingArbiter,AuthorityAuction}{Contract,Machine}.lean`
  - Emitted Solidity artifacts & roadmap: `armada-laconic-mono/armada-sol/out/`, `armada-laconic-mono/docs/plan.md`

### Nitro State-Channel & Charter Layer (`armada-nitro` & `armada-client`)
- **Feature & live PoS test status matrix:** `armada-nitro/docs/FEATURE_TEST_STATUS.md`
- **FROST hub-custodian decision record:** `armada-nitro/docs/decisions/2026-11-11-custodian-signs-with-frost.md`
- **Charter shielded pool (`PoolSol`, `transactOwned`, `ownedNullifierOf`):** `armada-nitro/env/armada-sol/PoolSol.sol`
- **Nitro adjudicator (`depositFromNote`, `challenge`, `checkpoint`, `conclude`, `reclaim`, `transfer`):** `armada-nitro/env/armada-sol/AdjudicatorSol.sol`
- **2-of-3 FROST EIP-1271 hub custodian:** `armada-nitro/env/armada-sol/HubCustodianSol.sol`
- **Per-channel `appDefinition` contracts:**
  - `armada-nitro/env/armada-sol/ConsensusAppSol.sol` (unanimous consensus; live payment & yield channels)
  - `armada-nitro/env/armada-sol/BondAppSol.sol` (slashing / retirement bond)
  - `armada-nitro/env/armada-sol/NameAppSol.sol` (decentralized naming with `appData` & turn-by-turn proofs)
- **Fast Foundry full-stack test:** `armada-nitro/test/CharterFullStack.t.sol`
- **Live PoS Charter lifecycle scenario:** `armada-nitro/env/gates/armada-charter-lifecycle/scenarios.ts`
- **Client spec & architecture:** `armada-client/docs/SPEC.md`

---

## 2. Canonical LaTeX Notation (for Diagrams & Notes)

### Operator Conventions
- `=`: deterministic computation / derivation (BIP-32 KDF, Poseidon hashes, circuit constraints)
- `\xleftarrow{\$}`: fresh random sampling (mnemonic, note randomness $\rho$)
- `\leftarrow`: on-chain state mutation ($\mathcal{N} \leftarrow \mathcal{N} \cup \{\mathsf{nf}_i\}$)

### Symbol Table

| Concept | LaTeX | Notes |
|---|---|---|
| Poseidon hash | `H(\cdot)` | Legend: $H = \text{Poseidon}$ |
| Spending keypair | `sk_s,\; pk_s` | $pk_s = (A_x, A_y)$ on BabyJubJub (EdDSA) |
| Viewing keypair | `sk_v,\; pk_v` | Ed25519 / X25519 for ECIES |
| Shield encryption keypair | `sk_{\mathrm{sh}},\; pk_{\mathrm{sh}}` | Sender's EOA-derived ECDH key (`RAILGUN_SHIELD`) |
| Nullifying key | `nk` | Private; $nk = H(sk_v)$ |
| Master public key | `\mathsf{mpk}` | $\mathsf{mpk} = H(A_x, A_y, nk)$ |
| Note public key | `\mathsf{npk}` | $\mathsf{npk} = H(\mathsf{mpk}, \rho)$ |
| Note randomness | `\rho` | 128-bit random ($\rho \xleftarrow{\$} \{0,1\}^{128}$) |
| Token ID | `\tau` | ERC-20 address zero-extended to field element |
| Gross / fee / net value | `v,\; f,\; v'` | $v' = v - f$ |
| Shield ciphertext | `\mathrm{ct}` | $\mathrm{ct} = (c_1, c_2, pk_{\mathrm{sh}})$ |
| Note commitment (leaf) | `C` | $C = H(\mathsf{npk}, \tau, v')$; $C_i^{\mathrm{in}}, C_j^{\mathrm{out}}$ |
| Leaf index & Merkle path | `\ell,\; \vec{h}` | Script $\ell$ avoids confusion with $1$ |
| Merkle root | `R` | Updated root: $R'$ |
| Nullifier | `\mathsf{nf}` | $\mathsf{nf}_i = H(nk, \ell_i)$ (avoids $\nu$ vs $v$) |
| `boundParamsHash` | `B` | Public input binding chain, tree, `adaptContract`, `adaptParams` |
| EdDSA signature | `\sigma` | Signed with $sk_s$ |
| Groth16 proof | `\pi` | Verified via $\mathrm{Verify}_{\mathrm{vk}}(\pi, \text{pub})$ |
| On-chain `rootHistory` | `\mathcal{R}` | Append-only set of valid historical roots |
| On-chain `nullifiers` | `\mathcal{N}` | Set of spent nullifiers (per tree) |

### Phase Equations
1. **Keys:**
   $$(sk_s,\, pk_s) = \mathrm{Derive}_s(\mathrm{seed}), \quad (sk_v,\, pk_v) = \mathrm{Derive}_v(\mathrm{seed})$$
   $$nk = H(sk_v), \quad \mathsf{mpk} = H(A_x,\, A_y,\, nk), \quad \mathsf{addr} = (\mathsf{mpk},\, pk_v)$$
2. **Shield:**
   $$\rho \xleftarrow{\$} \{0,1\}^{128}, \quad \mathsf{npk} = H(\mathsf{mpk},\, \rho), \quad v' = v - f, \quad C = H(\mathsf{npk},\, \tau,\, v')$$
   $$\mathcal{R} \leftarrow \mathcal{R} \cup \{R'\}$$
3. **Circuit (`Transact.circom`):**
   - $C_i = H\big(H(\mathsf{mpk},\, \rho_i),\, \tau,\, v_i\big)$
   - $\mathrm{MerkleRoot}(C_i,\, \ell_i,\, \vec{h}_i) = R$ *(inclusion proved in-circuit)*
   - $\mathsf{nf}_i = H(nk,\, \ell_i)$ with $\ell_i \neq \ell_{i'}$
   - $\sum_i v_i^{\mathrm{in}} = \sum_j v_j^{\mathrm{out}}$ with all $v < 2^{120}$
   - $\mathrm{Verify}_{pk_s}\!\big(\sigma,\; H(R,\, B,\, \vec{\mathsf{nf}},\, \vec{C}^{\mathrm{out}})\big)$
4. **On-chain (`TransactModule` / `PoolSol`):**
   $$R \in \mathcal{R}, \quad \mathrm{Verify}_{\mathrm{vk}}(\pi,\, \text{pub}), \quad \mathsf{nf}_i \notin \mathcal{N} \text{ (exclusion checked on-chain)}$$
   $$\mathcal{N} \leftarrow \mathcal{N} \cup \{\mathsf{nf}_i\}, \quad \mathcal{R} \leftarrow \mathcal{R} \cup \{R'\}$$

---

## 3. `ShieldNote` ECIES Packing (`bytes32[3]`)

Inside `shield-note.js:L58-L85`:
- Shared key: $k = \mathrm{ECDH}(sk_{\mathrm{sh}},\, pk_v)$
- $c_1 = \mathrm{AES\text{-}256\text{-}GCM}_k(\rho)$ (`16B iv + 16B tag + 16B data = 48B`): authenticated so scanning wallets get an immediate pass/fail when trial-decrypting `Shield` events.
- $c_2 = \mathrm{AES\text{-}256\text{-}CTR}_{sk_{\mathrm{sh}}}(pk_v)$ (`16B iv + 32B data = 48B`): lets the sender recover their own shield history; uses CTR (no 16B auth tag) so total size is **exactly 96 bytes (`bytes32[3]`)**, and integrity is still verified transitively because the recovered $pk_v$ is fed into $k = \mathrm{ECDH}(sk_{\mathrm{sh}}, pk_v)$ to check the GCM tag on $c_1$.

```text
encryptedBundle[0] (32B) = random.iv (16B)   || random.tag (16B)   ← AES-GCM
encryptedBundle[1] (32B) = random.data (16B) || receiver.iv (16B)  ← GCM data + CTR iv
encryptedBundle[2] (32B) = receiver.data (32B)                     ← AES-CTR (pk_v)
shieldKey          (32B) = pk_sh                                   ← sender ECDH pubkey
```

---

## 4. Recommended Vertical Diagram Layout (3 Columns × 4 Phases)

```text
  CLIENT / WALLET          ZK CIRCUIT / DETAIL             ON-CHAIN
    (Private)          (Transact.circom / ECIES)      (PrivacyPool / PoolSol)
┌──────────────────┐     ┌────────────────────────┐     ┌──────────────────┐
│ Phase 1: Keys    │     │                        │     │                  │
│ BIP-32, nk, mpk  │     │                        │     │                  │
├──────────────────┤     ├────────────────────────┤     ├──────────────────┤
│ Phase 2: Shield  │····▶│ [CLIENT-SIDE DETAIL]   │────▶│ ShieldModule +   │
│ createShieldReq  │     │ ShieldNote (npk, ECIES)│     │ MerkleModule     │
│                  │     │                        │     │ -> R' in R_hist  │
├──────────────────┤     ├────────────────────────┤     ├──────────────────┤
│ Phase 3: Spend   │────▶│ Transact.circom        │     │                  │
│ witness + EdDSA  │     │ 5 constraints          │     │                  │
│                  │     │ (inclusion in-circuit) │     │                  │
├──────────────────┤     ├────────────────────────┤     ├──────────────────┤
│                  │     │ public inputs + proof  │────▶│ TransactModule   │
│                  │     │ (R, B, nf[], C_out[])  │     │ verify(), nf!∈N  │
│                  │     │                        │     │ N <- nf, R <- R' │
└──────────────────┘     └────────────────────────┘     └──────────────────┘
                                                               │
                                               (Optional Nitro extension)
                                               depositFromNote -> AdjudicatorSol
                                               <-> HubCustodianSol (2-of-3 FROST)
                                               -> AllocationType.SHIELD -> Phase 2
```
