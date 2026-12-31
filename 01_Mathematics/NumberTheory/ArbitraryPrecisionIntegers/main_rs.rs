---
[dependencies]
num-bigint = "0.4.6"
num-traits = "0.2.19"
---
// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use num_bigint::BigUint;
use num_traits::pow;

fn main() {
    // Compute innermost exponent: 3^2 = 9
    // We can use standard primitive types for the exponents
    let exp1: u32 = 3u32.pow(2); 

    // Compute middle exponent: 4^(3^2) = 4^9 = 262,144
    let exp2: u32 = 4u32.pow(exp1);

    // Compute final result: 5^(4^(3^2)) = 5^262144
    // We use BigUint for the final extremely large number
    let base = BigUint::from(5u32);
    let y = pow(base, exp2 as usize);

    let y_str = y.to_string();
    let len = y_str.len();

    let first_20 = if len > 20 { &y_str[..20] } else { &y_str };
    let last_20 = if len > 20 { &y_str[len - 20..] } else { &y_str };

    println!("5**4**3**2 = {}...{} and has {} digits", first_20, last_20, len);
}
