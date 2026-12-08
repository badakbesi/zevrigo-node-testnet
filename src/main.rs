//! MOD-18: Program layanan jaringan testnet Zevrigo Coin (`zevrigo-testnet-service`).

#![forbid(unsafe_code)]

use std::process::ExitCode;

use zevrigo_testnet_service::{
    Command, USAGE, init_logging, parse_args, run_faucet, run_pengendali, run_rpc, run_web,
};

const BIN_NAME: &str = "zevrigo-testnet-service";

fn main() -> ExitCode {
    match parse_args(std::env::args().skip(1)) {
        Ok(Command::Help) => {
            println!("{USAGE}");
            ExitCode::SUCCESS
        }
        Ok(Command::Version) => {
            println!("{BIN_NAME} {}", env!("CARGO_PKG_VERSION"));
            ExitCode::SUCCESS
        }
        Ok(Command::Rpc(config)) => {
            init_logging();
            match run_rpc(&config) {
                Ok(()) => ExitCode::SUCCESS,
                Err(error) => {
                    eprintln!("{BIN_NAME}: {error}");
                    ExitCode::FAILURE
                }
            }
        }
        Ok(Command::Faucet(config)) => {
            init_logging();
            match run_faucet(&config) {
                Ok(()) => ExitCode::SUCCESS,
                Err(error) => {
                    eprintln!("{BIN_NAME}: {error}");
                    ExitCode::FAILURE
                }
            }
        }
        Ok(Command::Web(config)) => {
            init_logging();
            match run_web(&config) {
                Ok(()) => ExitCode::SUCCESS,
                Err(error) => {
                    eprintln!("{BIN_NAME}: {error}");
                    ExitCode::FAILURE
                }
            }
        }
        Ok(Command::Pengendali(config)) => {
            init_logging();
            match run_pengendali(&config) {
                Ok(()) => ExitCode::SUCCESS,
                Err(error) => {
                    eprintln!("{BIN_NAME}: {error}");
                    ExitCode::FAILURE
                }
            }
        }
        Err(error) => {
            eprintln!("{BIN_NAME}: {error}");
            eprintln!();
            eprintln!("{USAGE}");
            ExitCode::from(2)
        }
    }
}
