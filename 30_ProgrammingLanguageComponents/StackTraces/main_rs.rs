---
[profile.release]
debug = "line-tables-only"
---
// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Prints std::backtrace::Backtrace, the frames from `inner` up to `main` only (frame numbers dropped): the frames above `main` (the Rust
// runtime start-up and the C runtime) and the frames of the capture call itself are left out because their names
// and paths vary by toolchain. Each "at" path is reduced to its base file name.
use std::backtrace::Backtrace;

#[inline(never)]
fn inner() {
    let trace = Backtrace::force_capture().to_string();
    let lines: Vec<&str> = trace.lines().collect();
    let mut printing = false;
    let mut i = 0;
    while i < lines.len() {
        let name = lines[i].trim().split_once(": ").map_or("", |p| p.1);
        if name == "inner" {
            printing = true;
        } else if name.starts_with("call_once") || name.starts_with("std::") {
            printing = false;
        }
        if printing {
            println!("{name}");
        }
        i += 1;
        // the frame's "at <path>:<line>:<col>" line follows its name
        if i < lines.len() && lines[i].trim_start().starts_with("at ") {
            if printing {
                let at = lines[i].trim_start()[3..].replace('\\', "/");
                println!("    at {}", at.rsplit('/').next().unwrap());
            }
            i += 1;
        }
    }
}

#[inline(never)]
fn middle() {
    inner();
    std::hint::black_box(());
}

#[inline(never)]
fn outer() {
    middle();
    std::hint::black_box(());
}

#[inline(never)]
fn main() {
    outer();
    std::hint::black_box(());
}
