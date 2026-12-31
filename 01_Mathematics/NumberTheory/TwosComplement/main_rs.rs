---
[dependencies]
---
// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data (32-bit patterns of !n + 1 for seven values; wrapping_add keeps i32::MIN from overflowing). See ATTRIBUTION.md.
fn main() {
    for i in [0i32, 1, -1, 42, -42, 2147483647, -2147483648] {
        let plus_one = (!i).wrapping_add(1);
        assert_eq!(plus_one, i.wrapping_neg()); // the RC solution: -(i) is the same as !(i) + 1
        // {:b} of an i32 prints its two's complement bit pattern
        println!("n={} bits={:032b} flipped={:032b} plus_one={:032b} result={}", i, i, !i, plus_one, plus_one);
    }
}
