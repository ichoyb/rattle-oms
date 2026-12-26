//! Thin CLI entrypoint for `oms-cli` (`generate`, `verify`, `bench`).

mod bench;
mod config;
mod digest;
mod generate;
mod protocol;
mod replay;

use std::env;
use std::ffi::OsString;
use std::io::{self, Write};
use std::path::{Path, PathBuf};
use std::process;

use crate::config::ENGINE_VARIANT;
use crate::digest::hex_digest;
use crate::protocol::load_stream;
use crate::replay::run_verify;

fn write_out(line: &str) -> Result<(), String> {
    let mut stdout = io::stdout().lock();
    writeln!(stdout, "{line}").map_err(|e| format!("stdout write failed: {e}"))
}

fn cmd_verify(input: &Path, split_only: bool) -> Result<(), String> {
    let (header, records, file_sha) = load_stream(input)?;
    if split_only {
        bench::validate_split(header.kind, &records)?;
    }
    let v = run_verify(header, &records)?;
    write_out(&format!("variant={ENGINE_VARIANT}"))?;
    write_out(&format!("input={}", input.display()))?;
    write_out(&format!("input_sha256={}", hex_digest(&file_sha)))?;
    write_out(&format!(
        "kind={:?} records={}",
        header.kind, header.record_count
    ))?;
    write_out(&format!(
        "accepted={} denied={} slices_emitted={}",
        v.stats.accepted, v.stats.denied, v.stats.slices_emitted
    ))?;
    write_out(&format!(
        "decision_digest={}",
        hex_digest(&v.decision_digest)
    ))?;
    write_out(&format!("output_digest={}", hex_digest(&v.output_digest)))?;
    if split_only {
        write_out(&format!("step_acc=0x{:016x}", v.step_acc))?;
    }
    write_out(&format!(
        "final_state_digest={}",
        hex_digest(&v.state_digest)
    ))?;
    write_out(&format!("expected_acc=0x{:016x}", v.expected_acc))?;
    Ok(())
}

fn usage() -> String {
    "Usage:\n  oms-cli generate --out-dir <DIR> [--full]\n  oms-cli verify --input <FILE>\n  oms-cli verify-split --input <FILE>\n  oms-cli bench-split --input <FILE> --iters <N>\n  oms-cli bench --input <FILE> [--warmup <N>] [--iters <N>]".to_string()
}

fn parse_usize_arg(args: &[OsString], idx: usize, flag: &str) -> Result<usize, String> {
    let raw = args
        .get(idx)
        .ok_or_else(|| format!("missing value for {flag}"))?;
    let s = raw
        .to_str()
        .ok_or_else(|| format!("non-UTF-8 integer value for {flag}"))?;
    s.parse::<usize>()
        .map_err(|_| format!("invalid integer '{s}' for {flag}"))
}

fn run_cli() -> Result<(), String> {
    let args: Vec<OsString> = env::args_os().collect();
    let Some(cmd) = args.get(1).and_then(|s| s.to_str()) else {
        return Err(usage());
    };

    match cmd {
        "generate" => {
            let mut out_dir = PathBuf::from("workloads");
            let mut full = false;
            let mut i = 2;
            while i < args.len() {
                match args[i].to_str() {
                    Some("--out-dir") => {
                        i += 1;
                        let val = args.get(i).ok_or_else(usage)?;
                        out_dir = PathBuf::from(val);
                    }
                    Some("--full") => full = true,
                    _ => return Err(usage()),
                }
                i += 1;
            }
            generate::generate_all(&out_dir, full, write_out)
        }
        "verify" | "verify-split" => {
            let mut input: Option<PathBuf> = None;
            let mut i = 2;
            while i < args.len() {
                if args[i].to_str() == Some("--input") {
                    i += 1;
                    let val = args.get(i).ok_or_else(usage)?;
                    input = Some(PathBuf::from(val));
                } else {
                    return Err(usage());
                }
                i += 1;
            }
            let path = input.ok_or_else(usage)?;
            cmd_verify(&path, cmd == "verify-split")
        }
        "bench-split" if args.len() == 6 && args[2] == "--input" && args[4] == "--iters" => {
            bench::run_split(
                Path::new(&args[3]),
                parse_usize_arg(&args, 5, "--iters")?,
                write_out,
            )
        }
        "bench" => {
            let mut input: Option<PathBuf> = None;
            let mut warmup = 2usize;
            let mut iters = 7usize;
            let mut i = 2;
            while i < args.len() {
                match args[i].to_str() {
                    Some("--input") => {
                        i += 1;
                        let val = args.get(i).ok_or_else(usage)?;
                        input = Some(PathBuf::from(val));
                    }
                    Some("--warmup") => {
                        i += 1;
                        warmup = parse_usize_arg(&args, i, "--warmup")?;
                    }
                    Some("--iters") => {
                        i += 1;
                        iters = parse_usize_arg(&args, i, "--iters")?;
                    }
                    _ => return Err(usage()),
                }
                i += 1;
            }
            let path = input.ok_or_else(usage)?;
            bench::run_bench(&path, warmup, iters, write_out)
        }
        _ => Err(usage()),
    }
}

fn main() {
    if let Err(err) = run_cli() {
        let _ = writeln!(io::stderr(), "error: {err}");
        process::exit(1);
    }
}
