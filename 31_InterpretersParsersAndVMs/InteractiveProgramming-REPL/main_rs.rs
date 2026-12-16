---
[dependencies]
---
// Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Rust (the standard toolchain) has no interactive mode (REPL); this program defines f(a, b, sep) and prints the result of
// f("Rosetta", "Code", ":"), which is Rosetta::Code.
fn f<'a>(s1: &'a str, s2: &'a str, sep: &'a str) -> String {
    [s1, sep, sep, s2].iter().map(|x| *x).collect()
}

fn main() {
    println!("{}", f("Rosetta", "Code", ":"));
}
