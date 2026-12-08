# syntax=docker/dockerfile:1
# Paket Docker Zevrigo Coin TESTNET: image `zevrigo:testnet` (8 Des 2026, RENCANA_PEMISAHAN_TESTNET.md F4 langkah 1).
#
# Menggantikan sisa salinan regtest yang dulu ada di berkas ini (COPY regtest/..., CMD --regtest, ditandai "TIDAK
# TERPAKAI"). Testnet kini punya image SENDIRI, dibangun HANYA dari sumber testnet (AGENDA A16):
#   zevrigo                    repo inti (git worktree zevrigo_lab/zevrigo, commit terkunci): zevrigo-node, -miner, -cli
#   zevrigo-explorer-testnet   indexer + API + antarmuka web explorer (terkunci ke testnet)
#   zevrigo-node-testnet       zevrigo-testnet-service: gerbang RPC, faucet, pengendali (repo ini)
# Beda dari image regtest: tanpa blog (blog dipakai bersama lintas jaringan dan disajikan stack regtest), tanpa
# program `zevrigo-regtest`.
#
# Konteks build = folder zevrigo-testnet (SATU tingkat di atas repo ini). Yang masuk konteks hanya daftar izin di
# Dockerfile.dockerignore (dibaca BuildKit karena namanya <Dockerfile>.dockerignore). Dari folder repo ini:
#
#   make docker-build        (docker build -f Dockerfile -t zevrigo:testnet ..)
#   docker compose build     (compose.yaml: context .., dockerfile zevrigo-node-testnet/Dockerfile)

ARG RUST_IMAGE=rust:1.99.0-slim-trixie@sha256:2752b332db73fdbb7dc576f06c82ed1f312005784ef913d7e04a28f5f55dc581
ARG NODE_IMAGE=node:24.22.0-trixie-slim@sha256:a6155384446670e9719bdc4fd0ebe4d4b29fb32a8d6aa523da3547a6cfbcf22c
ARG RUNTIME_IMAGE=debian:trixie-slim@sha256:f6b08b09a05725f9431502d3b5714f5c4576e82c1a84fa1debe0c24a7e0c3ec4

# 1. Program Rust (release, Cargo.lock tiap repo dikunci). Tiga workspace dengan susunan folder sama seperti di disk
#    (zevrigo, zevrigo-explorer-testnet, zevrigo-node-testnet bersebelahan), jadi path `../zevrigo` di Cargo.toml tetap
#    benar. Hasil build bersama di /src/target. rust-toolchain.toml dan .cargo tidak masuk konteks: versi Rust dari image.
FROM ${RUST_IMAGE} AS rust-build
# RandomX (DEC-01): randomx-rs membangun kode C++ resmi lewat cmake, make, dan g++ (image rust slim tidak berisi make).
RUN apt-get update \
 && apt-get install -y --no-install-recommends cmake make g++ \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY zevrigo ./zevrigo
COPY zevrigo-explorer-testnet/Cargo.toml zevrigo-explorer-testnet/Cargo.lock ./zevrigo-explorer-testnet/
COPY zevrigo-explorer-testnet/src ./zevrigo-explorer-testnet/src
COPY zevrigo-node-testnet/Cargo.toml zevrigo-node-testnet/Cargo.lock ./zevrigo-node-testnet/
COPY zevrigo-node-testnet/src ./zevrigo-node-testnet/src
COPY zevrigo-node-testnet/mesin ./zevrigo-node-testnet/mesin
# Penjaga daftar izin: bila Dockerfile.dockerignore tidak dipakai, konteks memuat seluruh folder dan build berhenti.
# zevrigo/.git adalah BERKAS penunjuk worktree (bukan folder) -- juga tidak boleh ikut.
RUN for f in zevrigo/rust-toolchain.toml zevrigo/.cargo zevrigo/target zevrigo/docs zevrigo/.git \
             zevrigo-node-testnet/target zevrigo-node-testnet/mesin/target zevrigo-explorer-testnet/target; do \
      if [ -e "$f" ]; then echo "konteks build memuat $f: Dockerfile.dockerignore tidak dipakai" >&2; exit 1; fi; \
    done
# Penjaga sebaliknya: modul Rust bernama target tetap ikut (Q151 percobaan 1).
RUN test -f zevrigo/crates/pow/src/target/mod.rs || { echo "konteks build tidak memuat crates/pow/src/target" >&2; exit 1; }
ENV CARGO_TARGET_DIR=/src/target
RUN cd zevrigo && cargo build --release --locked -p zevrigo-node -p zevrigo-miner -p zevrigo-cli
RUN cd zevrigo-explorer-testnet && cargo build --release --locked --bin zevrigo-explorer
RUN cd zevrigo-node-testnet && cargo build --release --locked --bin zevrigo-testnet-service
RUN mkdir /out \
 && cp target/release/zevrigo-node target/release/zevrigo-miner target/release/zevrigo-cli \
       target/release/zevrigo-explorer target/release/zevrigo-testnet-service /out/

# 2. Antarmuka web explorer testnet (Next.js static export): paket dari package-lock.json tanpa skrip pasang.
FROM ${NODE_IMAGE} AS web-build
WORKDIR /web
COPY zevrigo-explorer-testnet/web/package.json zevrigo-explorer-testnet/web/package-lock.json ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY zevrigo-explorer-testnet/web ./
RUN npm run build

# 3. Runtime: Debian slim, pengguna biasa (uid 10001), data di volume /data.
FROM ${RUNTIME_IMAGE}
RUN groupadd --system --gid 10001 zevrigo \
 && useradd --system --uid 10001 --gid zevrigo --home-dir /data --no-create-home --shell /usr/sbin/nologin zevrigo \
 && mkdir -p /data /usr/share/zevrigo \
 && chown zevrigo:zevrigo /data
COPY --from=rust-build /out/ /usr/local/bin/
COPY --from=web-build /web/out /usr/share/zevrigo/web
LABEL org.zevrigo.jaringan="testnet"
USER zevrigo
WORKDIR /data
VOLUME ["/data"]
ENTRYPOINT ["zevrigo-node"]
CMD ["--testnet", "--datadir", "/data"]
