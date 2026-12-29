.PHONY: help setup check-tools test-poc test-nitro trace-charter trace-adjudicator trace-pool trace-frost build-client test-client run-daemon run-web

help:
	@echo "Armada & Nitro Workspace Shortcuts"
	@echo ""
	@echo "  Setup & Diagnostics:"
	@echo "    make setup            Clone/update armada-poc, armada-nitro (integrated), armada-client (integrated)"
	@echo "    make check-tools      Verify installed toolchains (node, forge, cargo, python3)"
	@echo ""
	@echo "  Tier 1 - armada-poc (Hardhat):"
	@echo "    make test-poc         Run PrivacyPool integration tests"
	@echo ""
	@echo "  Tier 2 - armada-nitro (Foundry Charter suite):"
	@echo "    make test-nitro       Run all Charter Foundry tests"
	@echo "    make trace-charter    Run CharterFullStack.t.sol with -vvvv call traces"
	@echo "    make trace-adjudicator Run AdjudicatorSol.t.sol with -vvv"
	@echo "    make trace-pool       Run PoolSol.t.sol (real Groth16 pairing checks)"
	@echo "    make trace-frost      Run HubCustodianSol.t.sol (2-of-3 FROST verification)"
	@echo ""
	@echo "  Tier 3 - armada-client (Rust daemon + web UI):"
	@echo "    make build-client     Build Rust crates + TS packages/apps"
	@echo "    make test-client      Run cargo test + npm run check"
	@echo "    make run-daemon       Start armada-daemon on 127.0.0.1:8080 (--enable-relayer)"
	@echo "    make run-web          Serve armada-client/apps/web on 127.0.0.1:8090"

setup:
	./scripts/setup.sh

check-tools:
	@for cmd in node npm forge anvil cast cargo rustc python3 docker laconic-so; do \
		printf "%-12s: " "$$cmd"; \
		which "$$cmd" 2>/dev/null || echo "missing"; \
	done

test-poc:
	cd armada-poc && npm test

test-nitro:
	cd armada-nitro && forge test

trace-charter:
	cd armada-nitro && forge test --match-path test/CharterFullStack.t.sol -vvvv

trace-adjudicator:
	cd armada-nitro && forge test --match-path test/AdjudicatorSol.t.sol -vvv

trace-pool:
	cd armada-nitro && forge test --match-path test/PoolSol.t.sol -vvv

trace-frost:
	cd armada-nitro && forge test --match-path test/HubCustodianSol.t.sol -vvv

build-client:
	cd armada-client && cargo build && npm ci && npm run build

test-client:
	cd armada-client && cargo test && npm run check

run-daemon:
	mkdir -p armada-client/data
	cd armada-client && ./target/debug/armada-daemon --listen 127.0.0.1:8080 --db ./data/armada.sqlite3 --enable-relayer

run-web:
	python3 -m http.server 8090 --directory armada-client/apps/web
