---
[dependencies]
---
// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn check_isin(isin: &str) -> bool {
    if isin.len() != 12 {
        return false;
    }

    let mut digits = Vec::with_capacity(24); // Max possible digits after expansion

    for (i, c) in isin.chars().enumerate() {
        match c {
            '0'..='9' => {
                if i < 2 {
                    return false;
                }
                digits.push(c as u32 - 48);
            }
            'A'..='Z' => {
                if i == 11 {
                    return false;
                }
                let val = c as u32 - 55;
                digits.push(val / 10);
                digits.push(val % 10);
            }
            _ => return false,
        }
    }

    // Luhn algorithm: sum from right to left
    let mut sum = 0;
    for (i, &val) in digits.iter().rev().enumerate() {
        if i % 2 == 1 {
            let mut doubled = val * 2;
            if doubled > 9 {
                doubled -= 9;
            }
            sum += doubled;
        } else {
            sum += val;
        }
    }

    sum % 10 == 0
}

fn main() {
    let test_cases = vec![
        "US0378331005",
        "US0373831005",
        "U50378331005",
        "US03378331005",
        "AU0000XVGZA3",
        "AU0000VXGZA3",
        "FR0000988040",
    ];

    let results: Vec<bool> = test_cases.into_iter().map(check_isin).collect();
    let shown: Vec<&str> = results.iter().map(|&b| if b { "True" } else { "False" }).collect();
    println!("[{}]", shown.join(", "));
    // Output: [true, false, false, false, true, true, true]
}
