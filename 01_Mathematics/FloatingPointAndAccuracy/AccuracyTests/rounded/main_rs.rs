---
[dependencies]
---
// Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
// Existing Rust version from this collection (written before the 18-language conversion). ../RESULTS.md compares the languages.
// round_ties_even() sends a half to the even neighbour; Rust's round() sends it away from zero.
use std::f64;

// Function to round a value to a specified number of significant figures
// using the "round half to even" (Banker's Rounding) tie-breaking rule.
fn sciround(value: f64, sigfigs: i32) -> String {
    if value == 0.0 {
        return "0".to_string();
    }

    let sign = if value < 0.0 { -1.0 } else { 1.0 };
    let abs_value = value.abs();

    // The exponent is the power of 10 for the most significant digit (10^exponent).
    let exponent = (abs_value.log10()).floor() as i32 + 1;

    let power_scale = (sigfigs - exponent) as f64;
    let factor = f64::powf(10.0, power_scale);
    let factor_p1 = f64::powf(10.0, power_scale + 1.0);
    let factor_m1 = f64::powf(10.0, power_scale - 1.0);

    // sigfigp1: The digit to the right of the last significant digit.
    let sigfigp1_float = abs_value * factor_p1;
    let sigfigp1 = sigfigp1_float.trunc() as i64 - (sigfigp1_float / 10.0).trunc() as i64 * 10;
    
    // sigfig: The last significant digit.
    let sigfig_float = abs_value * factor;
    let sigfig = sigfig_float.trunc() as i64 - (abs_value * factor_m1).trunc() as i64 * 10;
    
    let wholenumber: f64;

    // Custom Banker's rounding for the half-way case (sigfigp1 == 5)
    if sigfigp1 == 5 && sigfig % 2 == 0 {
        // Round down (i.e., take the floor of the scaled number)
        wholenumber = (abs_value * factor).floor();
    } else {
        // Standard rounding (using Rust's round_ties_even)
        wholenumber = (abs_value * factor).round_ties_even();
    }

    // Recalculate the original value with the rounded significant figures
    let result_value = sign * wholenumber / factor;
    
    // Convert to string.
    format!("{}", result_value)
}

fn main() {
    let digt: i32 = 10;
    let numerators: Vec<f64> = vec![
        1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0, 16.0, 17.0, 18.0,
        56998.0, 56999.0, 57000.0, 57001.0, 57002.0, 57003.0, 57004.0, 57005.0, 57006.0
    ];

    for num in numerators {
        println!("{}", sciround(num / 9.0, digt)); // <-- Changed to println!
        if num <= 18.0 {
            println!("{}", sciround(num / 7.0, digt)); // <-- Changed to println!
        }
    }
}