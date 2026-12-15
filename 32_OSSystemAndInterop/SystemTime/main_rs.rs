---
[dependencies]
chrono = "0.4"
---
// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
use chrono::prelude::*;

fn main() {
    let utc: DateTime<Utc> = Utc::now();
    eprintln!("{}", utc.format("%d/%m/%Y %T"));
    println!("System time read: year >= 2025: {}", utc.year() >= 2025);
}
