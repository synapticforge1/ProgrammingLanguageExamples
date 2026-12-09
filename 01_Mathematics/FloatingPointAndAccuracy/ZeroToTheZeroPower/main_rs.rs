---
[dependencies]
rust_decimal = { version = "1.40", features = ["maths"] }
---
use rust_decimal::prelude::*;
use rust_decimal::MathematicalOps; // Now works with the "maths" feature enabled
use std::str::FromStr;

fn main() {
    // We store the original string representation to match Python's output exactly
    // Python zeroes: [0, 0.0, Decimal('0'), 0, -0.0, Decimal('-0.0')]
    let zeroes = vec![
        ("0", 0.0, Some(Decimal::from(0))),
        ("0.0", 0.0, None),
        ("0", 0.0, Some(Decimal::from(0))),
        ("0", 0.0, Some(Decimal::from(0))),
        ("-0.0", -0.0, None),
        ("-0.0", -0.0, Some(Decimal::from_str("-0.0").unwrap())),
    ];

    for (i_str, i_f, i_d) in &zeroes {
        for (j_str, j_f, _j_d) in &zeroes {
            let ans: String;

            // Python logic: if isinstance(i, (int, float))
            if i_d.is_none() || *i_str == "0" {
                // Explicitly cast to f64 to fix the E0689 ambiguity error
                let result = (*i_f as f64).powf(*j_f as f64);
                ans = format!("{:.1}", result);
            } 
            // Python logic: elif isinstance(i, Decimal)
            else if let Some(dec_val) = i_d {
                // Python logic: result = i ** int(j)
                let exp = *j_f as i64;
                ans = dec_val.powi(exp).to_string();
            } else {
                ans = "<Unsupported type>".to_string();
            }

            // Matches Python: print(f"{i:>5} ** {j:<5} {'=':<3} {ans}")
            println!("{:>5} ** {:<5} =   {}", i_str, j_str, ans);
        }
    }
}