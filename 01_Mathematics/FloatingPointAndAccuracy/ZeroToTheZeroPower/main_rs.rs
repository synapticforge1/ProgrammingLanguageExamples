---
[dependencies]
rust_decimal = { version = "1.40", features = ["maths"] }
---
// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the int rows (1 and 4) now take the float branch because they carry no Decimal, row 3 takes the Decimal branch, and Decimal 0 ** 0 prints <Exception raised> as the Python version does (rust_decimal returns 1).
use rust_decimal::prelude::*;
use rust_decimal::MathematicalOps; // Now works with the "maths" feature enabled
use std::str::FromStr;

fn main() {
    // We store the original string representation to match Python's output exactly
    // Python zeroes: [0, 0.0, Decimal('0'), 0, -0.0, Decimal('-0.0')]
    let zeroes = vec![
        ("0", 0.0, None),
        ("0.0", 0.0, None),
        ("0", 0.0, Some(Decimal::from(0))),
        ("0", 0.0, None),
        ("-0.0", -0.0, None),
        ("-0.0", -0.0, Some(Decimal::from_str("-0.0").unwrap())),
    ];

    for (i_str, i_f, i_d) in &zeroes {
        for (j_str, j_f, _j_d) in &zeroes {
            let ans: String;

            // Python logic: if isinstance(i, (int, float))
            if i_d.is_none() {
                // Explicitly cast to f64 to fix the E0689 ambiguity error
                let result = (*i_f as f64).powf(*j_f as f64);
                ans = format!("{:.1}", result);
            } 
            // Python logic: elif isinstance(i, Decimal)
            else if let Some(dec_val) = i_d {
                // Python logic: result = i ** int(j)
                let exp = *j_f as i64;
                ans = if dec_val.is_zero() && exp == 0 {
                    "<Exception raised>".to_string() // Python decimal: 0 ** 0 raises InvalidOperation
                } else {
                    dec_val.powi(exp).to_string()
                };
            } else {
                ans = "<Unsupported type>".to_string();
            }

            // Matches Python: print(f"{i:>5} ** {j:<5} {'=':<3} {ans}")
            println!("{:>5} ** {:<5} =   {}", i_str, j_str, ans);
        }
    }
}