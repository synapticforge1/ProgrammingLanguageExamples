---
[dependencies]
num-traits = "0.2"
num-bigint = "0.4"
---
// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use num_bigint::BigUint;
use num_traits::One;

fn generate_fibonacci(n: usize) -> Vec<BigUint> {
    if n == 0 { return vec![]; }
    if n == 1 { return vec![BigUint::one()]; }

    let mut fib = vec![BigUint::one(), BigUint::one()];
    for i in 2..n {
        let next_val = &fib[i - 2] + &fib[i - 1];
        fib.push(next_val);
    }
    fib
}

fn main() {
    let n = 1000;
    let numbers = generate_fibonacci(n);

    let mut first_digits = [0; 10];
    for number in &numbers {
        // Convert to string and grab the first character
        let num_str = number.to_string();
        if let Some(first_char) = num_str.chars().next() {
            if let Some(digit) = first_char.to_digit(10) {
                first_digits[digit as usize] += 1;
            }
        }
    }

    println!("{:<12}{:<12}{:<12}", "digit", "actual", "expected");
    
    for i in 1..=9 {
        let actual = first_digits[i] as f64 / n as f64;
        let expected = (1.0 + 1.0 / i as f64).log10();
        
        println!(
            "{:<12}{:<12.6}{:<12.6}",
            i, actual, expected
        );
    }
}