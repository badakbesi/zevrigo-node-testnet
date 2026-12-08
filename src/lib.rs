//! MOD-18: Pustaka layanan jaringan testnet Zevrigo Coin (`zevrigo-testnet-service`).
//!
//! Testnet adalah jaringan PoW RandomX publik terbuka. Satu program dengan beberapa mode, masing-masing
//! dijalankan sebagai proses sendiri di belakang Cloudflare Tunnel dengan hostname sendiri:
//! - `rpc` ([`gateway`], TSK-M53): gerbang RPC untuk wallet peserta. Hanya metode aman yang diteruskan ke node, dengan
//!   batas laju per pengunjung ([`limit`]) tanpa menyimpan alamat IP.
//! - `faucet` ([`faucet`], TSK-M54 bagian A, TSK-M72): faucet testnet, 100 ZVRG per permintaan dari wallet faucet,
//!   sekali per alamat dan paling banyak 5 kali per pengunjung dalam 24 jam, dengan batas harian. Tanpa menyimpan
//!   alamat IP. Genesis `G` testnet dikunci ke titik NUMS BIP341 (kunci rahasia tidak diketahui siapa pun), sehingga
//!   tidak ada upacara genesis maupun treasury.
//! - `web` ([`site`], TSK-M64): situs statis, misalnya blog resmi `apps/blog`, dengan aturan penyajian yang sama dengan
//!   explorer (jalur aman, kebijakan keamanan konten dengan hash skrip inline).
//! - `pengendali` ([`pengendali`], DEC-45, RENCANA_T17): pengendali jarak jauh Zevrigo Node di VPS. Menjalankan node dan
//!   penambang sendiri lewat mesin aplikasi desktop (`zevrigo-node-mesin`) dan menerima perintah JSON-RPC bertoken.
//! - `daftar` (TSK-M55): belum tersedia.
//!
//! [`cli`] membaca argumen program.

#![forbid(unsafe_code)]

pub mod cli;
pub mod faucet;
pub mod gateway;
pub mod limit;
pub mod pengendali;
pub mod site;

pub use cli::{
    ArgError, Command, DEFAULT_DAILY_LIMIT, DEFAULT_FAUCET_AMOUNT, DEFAULT_FAUCET_PORT,
    DEFAULT_FAUCET_RATE, DEFAULT_NODE_URL, DEFAULT_ORIGIN, DEFAULT_PENGENDALI_PORT,
    DEFAULT_PENGENDALI_RATE, DEFAULT_RATE, DEFAULT_RPC_PORT, DEFAULT_WEB_PORT, FaucetConfig,
    PengendaliConfig, RpcConfig, USAGE, WebConfig, parse_args,
};
pub use faucet::{
    FAUCET_PATH, Faucet, FaucetError, FaucetStatus, Payout, RouterOptions, Settings,
    faucet_client_ip, run_faucet,
};
pub use gateway::{
    ALLOWED_METHODS, CLIENT_IP_HEADER, Call, DemoError, MAX_BODY_BYTES, client_ip, init_logging,
    parse_call, router, run_rpc,
};
pub use limit::{Limits, MAX_CLIENTS, Rate, RateLimiter};
pub use pengendali::{METODE_PENGENDALI, run_pengendali};
pub use site::run_web;

/// Identitas modul sesuai peta arsitektur di `AGENTS.md`.
pub const MODULE_ID: &str = "MOD-18";
