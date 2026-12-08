# Zevrigo Testnet Service (MOD-18). Crate inti dari ../zevrigo (git worktree repo inti, commit terkunci).
.PHONY: fmt fmt-check lint check-forbidden test deps check-all docker-build

fmt:
	cargo fmt --all

fmt-check:
	cargo fmt --all -- --check

lint:
	cargo clippy --workspace --all-targets -- -D warnings

check-forbidden:
	bash scripts/check-forbidden.sh

test:
	cargo test --workspace

deps:
	cargo tree --workspace --depth 1 -e normal

check-all: fmt-check lint check-forbidden test

# Paket Docker testnet (8 Des 2026): image zevrigo:testnet berisi node, CLI, dan miner (repo inti), explorer + antarmuka
# web (zevrigo-explorer-testnet), dan zevrigo-testnet-service (repo ini). Konteks build folder induk zevrigo-testnet;
# yang masuk konteks diatur Dockerfile.dockerignore.
docker-build:
	docker build -f Dockerfile -t zevrigo:testnet ..
