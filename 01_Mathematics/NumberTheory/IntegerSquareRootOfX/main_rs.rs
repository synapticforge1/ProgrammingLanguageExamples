---
[dependencies]
num-bigint = "0.4"
num-traits = "0.2"
---
// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the header and separator lines are main_py.py's literal lines, and the power and root print with commas (a commatize helper), so the output matches main_py.py.

use num_bigint::BigInt;
use num_traits::{One, Zero};

fn commatize(s: &str) -> String {
    let n = s.len();
    let mut out = String::new();
    for (i, c) in s.chars().enumerate() {
        if i > 0 && (n - i) % 3 == 0 {
            out.push(',');
        }
        out.push(c);
    }
    out
}

fn isqrt(x: &BigInt) -> BigInt {
    if x < &BigInt::zero() {
        panic!("Argument cannot be negative");
    }

    let mut q = BigInt::one();
    while q <= *x {
        q <<= 2;
    }

    let mut z = x.clone();
    let mut r = BigInt::zero();

    while q > BigInt::one() {
        q >>= 2;
        let mut t = z.clone();
        t -= &r;
        t -= &q;
        r >>= 1;

        if t >= BigInt::zero() {
            z = t;
            r += &q;
        }
    }
    r
}

fn main() {
    println!("The integer square root of integers from 0 to 65 are:");
    let mut output = String::new();
    for i in 0..=65 {
        let res = isqrt(&BigInt::from(i));
        output.push_str(&format!("{} ", res));
    }
    println!("{}", output.trim());

    println!("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:");
    println!("power                                    7 ^ power                                                 integer square root");
    println!("----- --------------------------------------------------------------------------------- -----------------------------------------");

    let mut pow7 = BigInt::from(7);
    let bi49 = BigInt::from(49);

    for i in (1..=73).step_by(2) {
        let root = isqrt(&pow7);
        println!(
            "{:>2} {:>84}   {:>41}",
            i,
            commatize(&pow7.to_string()),
            commatize(&root.to_string())
        );
        pow7 *= &bi49;
    }
}