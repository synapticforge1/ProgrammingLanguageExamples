// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import time

fn main() {
	t := time.utc()
	eprintln('${t.format_ss()} UTC')
	println('System time read: year >= 2025: ${t.year >= 2025}')
}
