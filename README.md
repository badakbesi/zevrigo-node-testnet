# Zevrigo Testnet

> **Tujuan jaringan `testnet` — 1 Des 2026:** pengujian lanjutan, termasuk ketahanan jaringan (node tersebar,
> partisi, reorg, beban nyata) dan keamanan cyber (Sybil/eclipse, DoS, audit) — perilaku dibuat sedekat mungkin
> dengan rencana mainnet, bukan sandbox cepat seperti regtest. Koin tetap tidak bernilai secara resmi (alokasi
> genesis `G` 10.000.000 ZVRG dikunci ke titik NUMS BIP341 — **tidak bisa dibelanjakan siapa pun**, bukan
> sekadar dikunci waktu seperti treasury regtest). Rincian lengkap + perbandingan keempat jaringan:
> [`ai_advisory_hub/TUJUAN_PEMISAHAN_JARINGAN.md`](../../ai_advisory_hub/TUJUAN_PEMISAHAN_JARINGAN.md).

> **Catatan provenance (1 Des 2026 malam, Quick):** README dan `compose.yaml` di folder ini DITULIS ULANG dari
> jejak sesi lama (`RENCANA_TESTNET.md`, `ai_advisory_hub/langkah/q225/*`) + diverifikasi terhadap kode nyata
> (`zevrigo/apps/node/src/daemon/mod.rs`: `TESTNET_SEEDS`, `default_p2p_port`), karena isi aslinya di folder ini
> ternyata masih salinan apa adanya dari `regtest/zevrigo-regtest` (akibat proses pemisahan folder A16 yang tidak
> menyadari ada repo testnet terpisah). Sebelum memasang ulang apa pun di VPS: bandingkan dulu dengan
> `https://github.com/badakbesi/zevrigo-testnet` (repo asli, commit `00a556f` per 30 Nov 2026) bila masih ada,
> karena sesi ini tidak punya akses browser/API untuk menariknya langsung.

Testnet adalah jaringan PoW RandomX **sungguhan** (bukan PoW dev seperti regtest) yang terbuka untuk umum sejak awal
(RENCANA_TESTNET.md, keputusan pencipta 30 Nov 2026): tanpa upacara genesis, tanpa treasury, tanpa vesting — berbeda
dari ekosistem demo regtest. Siapa pun boleh unduh node/miner/wallet dan ikut menambang atau menjalankan node tanpa
izin. Faucet kecil tersedia, diisi dari hasil tambang operator (PC pencipta), bukan dari alokasi genesis (karena `G`
testnet terkunci NUMS, benar-benar tidak bisa dipakai siapa pun).

**Status (1 Des 2026):** testnet pernah hidup (Q225e, 30 Nov 2026 21.27 WIB — 3 seed + PC saling terhubung, genesis
`e4b9f2fb41c16ea54aa7ab3f76f92d4cb69fa501c5c95e1317f9fcd49cace50c`), lalu publik baru bisa diakses kembali hari ini
setelah perbaikan bug token tunnel, dan sore ini progres tambang menuju target peluncuran **7 Desember 2026**
terhapus akibat pembersihan total data (lihat `ai_advisory_hub/SERAH_TERIMA.md` bagian 0, 1 Des 2026).

```bash
make check-all
cargo run -p zevrigo-node -- --testnet --help
```

## Tiga seed resmi + PC (bukan satu VPS pusat seperti regtest)

Berbeda dari regtest (satu VPS resmi, DEC-48), testnet memakai **3 seed sekaligus** sejak awal (VPS demo, VPS Eropa
`zevrigo-eu`, VPS roy) — PeerId masing-masing **sudah tertanam** di binary node lewat `TESTNET_SEEDS`
(`zevrigo/apps/node/src/daemon/mod.rs`, diisi Q225d). Node dengan `--seed-resmi` (bawaan untuk testnet, kecuali
`--tanpa-seed-resmi`) otomatis menyambung ke ketiganya.

| Mesin | Profile compose | Layanan |
|---|---|---|
| VPS demo | `testnet-seed` + `testnet-pusat` | node (seed), tunnel, explorer, gerbang RPC, faucet |
| VPS eu | `testnet-seed` | node (seed) + tunnel (token tunnel BARU sendiri, bukan punya regtest) |
| VPS roy | `testnet-seed` | node (seed) + tunnel (token tunnel BARU sendiri) |
| PC (pencipta) | `testnet-pc` | node-penambang-testnet + miner-berkala-testnet (RandomX sungguhan, isi faucet) |

Alasan VPS eu/roy TIDAK ikut menambang/melayani explorer-RPC-faucet: RAM tidak cukup untuk dataset RandomX
sungguhan (~2GB) bersamaan dengan layanan lain (keputusan pencipta 30 Nov 2026 17.15, berdasar pengukuran Q225a).

## Docker

Satu `compose.yaml` saja (BEDA dari regtest yang punya `compose.yaml` + `compose.publik.yaml` terpisah) — testnet
tidak punya varian "peserta lokal", hanya profile `testnet-seed`/`testnet-pusat`/`testnet-pc` di atas. Memakai
**image yang sama dengan regtest** (`zevrigo:regtest`) — testnet TIDAK punya image/Dockerfile sendiri; jaringan
dipilih lewat argumen `--testnet` di command, bukan lewat image (`Dockerfile` di folder ini adalah sisa salinan
regtest yang TIDAK terpakai — lihat peringatan di kepala berkas itu).

```bash
# VPS demo/eu/roy (di ~/zevrigo-testnet/susunan/.env masing-masing, lihat scripts/*.env.contoh):
cd ~/zevrigo-testnet/susunan && docker compose up -d --no-build
# PC:
COMPOSE_PROFILES=testnet-pc docker compose up -d
```

## Port (pola `x_80N`, berbeda per jaringan — lihat `default_p2p_port` di kode inti)

| Port | Testnet | Regtest | Mainnet (belum tersedia) |
|---|---|---|---|
| P2P TCP mentah | 18800 | 28800 | 8800 |
| RPC mentah | 18801 | 28801 | 8801 |
| HTTP explorer | 18802 | 28802 | 8802 |
| P2P WebSocket publik | 18803 | 28803 | 8803 |
| Gerbang RPC publik | 18804 | 28804 | 8804 |
| Faucet publik | 18805 | 28805 | — (tidak ada faucet mainnet) |

## Domain

`testnet-seed-p2p.zevrigo.online` (VPS demo, tunnel `zevrigo` yang sudah ada, dipakai bersama regtest — tanpa token
baru), `testnet-seed-p2p-eu.zevrigo.online` dan `testnet-seed-p2p-roy.zevrigo.online` (tunnel Cloudflare baru sendiri
per VPS, token masing-masing di `~/zevrigo-testnet/rahasia/tunnel.env`, izin `600`). Explorer/gerbang-RPC/faucet
publik (`testnet-explorer`/`testnet-gerbang-rpc`/`testnet-faucet` `.zevrigo.online`) terpusat di VPS demo saja,
mengikuti pola regtest — **route-nya belum dipasang** per 30 Nov 2026 (hanya seed-p2p yang sudah hidup di tunnel).

## Yang masih terbuka

- Verifikasi isi `compose.yaml` ini terhadap repo GitHub asli `badakbesi/zevrigo-testnet` (lihat catatan provenance
  di atas) sebelum dipakai memasang ulang apa pun di VPS.
- Route tunnel untuk `testnet-explorer`/`testnet-gerbang-rpc`/`testnet-faucet` belum dipasang.
- Besaran faucet per klaim dan batas per hari belum diputuskan (RENCANA_TESTNET.md butir 3).
- Domain dan biaya nyata tambahan — pertanyaan terbuka sejak 7 Nov 2026.
- Progres tambang hari ini (1 Des 2026) terhapus — perlu dimulai ulang menuju target 7 Des 2026.
