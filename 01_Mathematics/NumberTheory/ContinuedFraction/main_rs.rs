---
[dependencies]
bigdecimal = "0.4"
---
// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use bigdecimal::{BigDecimal, FromPrimitive};
use std::str::FromStr;

/// Sets the precision conceptually by parsing from strings or 
/// using high-precision calculations. BigDecimal handles arbitrary precision.
fn bd(val: &str) -> BigDecimal {
    BigDecimal::from_str(val).unwrap()
}

// Returns [a, b] for the continued fraction
fn sqrt2(n: i32) -> (BigDecimal, BigDecimal) {
    if n > 0 {
        (bd("2"), bd("1"))
    } else {
        (bd("1"), bd("1"))
    }
}

fn napier(n: i32) -> (BigDecimal, BigDecimal) {
    if n > 0 {
        let a = BigDecimal::from_i32(n).unwrap();
        let b = if n > 1 {
            BigDecimal::from_i32(n - 1).unwrap()
        } else {
            bd("1")
        };
        (a, b)
    } else {
        (bd("2"), bd("1"))
    }
}

fn pi(n: i32) -> (BigDecimal, BigDecimal) {
    let term = 2 * n - 1;
    let b_val = BigDecimal::from_i32(term * term).unwrap();
    if n > 0 {
        (bd("6"), b_val)
    } else {
        (bd("3"), b_val)
    }
}

fn calc<F>(f: F, n: i32) -> BigDecimal 
where 
    F: Fn(i32) -> (BigDecimal, BigDecimal) 
{
    let mut temp = bd("0");

    for ni in (1..=n).rev() {
        let (a, b) = f(ni);
        // temp = b / (a + temp)
        temp = b / (a + &temp);
    }

    let (a0, _) = f(0);
    a0 + temp
}

fn main() {
    // Note: To match the precision of Decimal.js exactly, 
    // we use the Display trait or formatting strings.
    
    let sqrt2_res = calc(sqrt2, 200);
    let e_res = calc(napier, 200);
    let pi_res = calc(pi, 200);

    println!("sqrt(2) ~ {:.50}", sqrt2_res);
    println!("e       ~ {:.50}", e_res);
    println!("pi      ~ {:.50}", pi_res);
}