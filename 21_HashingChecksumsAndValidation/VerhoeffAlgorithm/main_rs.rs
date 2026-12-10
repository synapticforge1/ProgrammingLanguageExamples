---
[dependencies]
---
// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
const MULTIPLICATION_TABLE: [[usize; 10]; 10] = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];

const INV: [usize; 10] = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9];

const PERMUTATION_TABLE: [[usize; 10]; 8] = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

fn verhoeff_checksum(n: &str, validate: bool, terse: bool, verbose: bool) -> Result<String, String> {
    if verbose {
        let mode = if validate { "Validation" } else { "Check digit" };
        println!("\n{} calculations for {}:\n\n i  ni  p[i,ni]   c\n------------------", mode, n);
    }

    // Python logic: dig = list(str(n if validate else 10 * n))
    let dig_str = if validate {
        n.to_string()
    } else {
        format!("{}0", n)
    };

    let mut c = 0;
    // dig[::-1]
    let reversed_digits: Vec<char> = dig_str.chars().rev().collect();

    for (i, ni_char) in reversed_digits.iter().enumerate() {
        let ni = ni_char.to_digit(10).ok_or("Invalid digit")? as usize;
        let p = PERMUTATION_TABLE[i % 8][ni];
        c = MULTIPLICATION_TABLE[c][p];
        
        if verbose {
            println!("{:2}  {}      {}    {}", i, ni, p, c);
        }
    }

    if verbose && !validate {
        println!("\ninv({}) = {}", c, INV[c]);
    }

    if !terse {
        if validate {
            println!("\nThe validation for '{}' is {}.", n, if c == 0 { "correct" } else { "incorrect" });
        } else {
            println!("\nThe check digit for '{}' is {}.", n, INV[c]);
        }
    }

    if validate {
        Ok((c == 0).to_string())
    } else {
        Ok(INV[c].to_string())
    }
}

fn main() {
    let test_cases = vec![
        ("236", false, false, true),
        ("2363", true, false, true),
        ("2369", true, false, true),
        ("12345", false, false, true),
        ("123451", true, false, true),
        ("123459", true, false, true),
        ("123456789012", false, false, false),
        ("1234567890120", true, false, false),
        ("1234567890129", true, false, false),
    ];

    for (n, va, t, ve) in test_cases {
        let _ = verhoeff_checksum(n, va, t, ve);
    }
}