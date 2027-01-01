---
[dependencies]
jiff = "0.2"
---
// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D99): jiff replaces chrono, which is no longer maintained.
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
use jiff::{tz::TimeZone, Timestamp};

fn main() {
    let utc = Timestamp::now().to_zoned(TimeZone::UTC);
    eprintln!("{}", utc.strftime("%Y-%m-%d %H:%M:%S UTC"));
    println!("System time read: year >= 2025: {}", utc.year() >= 2025);
}
