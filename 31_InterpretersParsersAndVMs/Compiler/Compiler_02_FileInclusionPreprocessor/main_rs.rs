// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan, no regex crate). Reads argv[1] or rsc/input.txt.
use std::env;
use std::fs;
use std::io::{self, Write};

fn is_space(c: u8) -> bool {
    matches!(c, b' ' | b'\t' | b'\n' | b'\r' | 0x0b | 0x0c)
}

// The next match of \sinclude\("[^"]+"\)\s that starts at or after `pos`: (index of "include", index of closing quote).
fn find_include(text: &str, pos: usize) -> Option<(usize, usize)> {
    let b = text.as_bytes();
    let key = "include(\"";
    let mut s = pos + 1;
    while let Some(rest) = text.get(s..) {
        let idx = s + rest.find(key)?;
        s = idx + 1;
        if !is_space(b[idx - 1]) {
            continue;
        }
        let j = idx + key.len();
        let k = j + text[j..].find('"')?;
        if k > j && k + 2 < b.len() && b[k + 1] == b')' && is_space(b[k + 2]) {
            return Some((idx, k));
        }
    }
    None
}

fn main() {
    let infile = env::args().nth(1).unwrap_or_else(|| "rsc/input.txt".to_string());
    let input = fs::read_to_string(&infile).expect("Error opening input file");
    let mut output = String::new();
    let mut pos = 0;
    while let Some((idx, k)) = find_include(&input, pos) {
        output.push_str(&input[pos..idx]);
        match fs::read_to_string(&input[idx + 9..k]) {
            Ok(content) => {
                output.push_str(&content);
                output.push_str(&input[k + 2..k + 3]);
            }
            Err(y) => {
                eprintln!("Warning: {}", y);
                output.push_str(&input[idx..k + 3]);
            }
        }
        pos = k + 3;
    }
    output.push_str(&input[pos..]);
    io::stdout().write_all(output.as_bytes()).unwrap();
}
