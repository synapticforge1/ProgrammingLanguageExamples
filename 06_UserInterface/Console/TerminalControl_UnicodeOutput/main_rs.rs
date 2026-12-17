// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_c.c (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (placeholder, D17): the file was the delta-bearing template, which is a different task; Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
use std::io::Write;

fn main() {
    let loc = ["LC_ALL", "LC_CTYPE", "LANG"]
        .iter()
        .filter_map(|n| std::env::var(n).ok())
        .find(|v| !v.is_empty())
        .unwrap_or_default();
    if !loc.to_uppercase().contains("UTF") {
        eprintln!("Unicode support is not announced by the locale.");
    }
    let mut out = std::io::stdout();
    out.write_all("\u{25b3}\n".as_bytes()).unwrap();
    out.flush().unwrap();
}
