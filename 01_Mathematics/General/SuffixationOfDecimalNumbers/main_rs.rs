---
[dependencies]
---
// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the test lines print as main_py does (arguments as given, None for an omitted digits, no base unless given), so every language prints the same text.
fn suffize(num: &str, digits: Option<usize>, base: u32) -> String {
    let suffixes = [
        "", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol",
    ];

    let exponent_distance = if base == 2 { 10 } else { 3 };
    let cleaned_num = num.trim().replace(',', "");

    // Extract sign
    let num_sign = if cleaned_num.starts_with('+') {
        "+"
    } else if cleaned_num.starts_with('-') {
        "-"
    } else {
        ""
    };

    let mut num_value: f64 = cleaned_num.parse::<f64>().unwrap_or(0.0).abs();
    let mut suffix_index = 0;

    if base == 10 && num_value >= 1e100 {
        suffix_index = 13;
        num_value /= 1e100;
    } else if num_value > 1.0 {
        let magnitude = num_value.log(base as f64).floor();
        suffix_index = ((magnitude / exponent_distance as f64).floor() as usize).min(12);
        num_value /= (base as f64).powi((exponent_distance * suffix_index) as i32);
    }

    let num_str = match digits {
        Some(d) => format!("{:.1$}", num_value, d),
        None => {
            let s = format!("{:.3}", num_value);
            let trimmed = s.trim_end_matches('0').trim_end_matches('.');
            if trimmed.is_empty() {
                "0".to_string()
            } else {
                trimmed.to_string()
            }
        }
    };

    let binary_suffix = if base == 2 { "i" } else { "" };
    format!(
        "{}{}{}{}",
        num_sign, num_str, suffixes[suffix_index], binary_suffix
    )
}

fn main() {
    // Test cases: (input string, optional digits, optional base)
    let tests: [(&str, Option<usize>, Option<u32>); 10] = [
        ("87,654,321", None, None),
        ("-998,877,665,544,332,211,000", Some(3), None),
        ("+112,233", Some(0), None),
        ("16,777,216", Some(1), None),
        ("456,789,100,000,000", Some(2), None),
        ("456,789,100,000,000", Some(2), Some(10)),
        ("456,789,100,000,000", Some(5), Some(2)),
        ("456,789,100,000.000e+00", Some(0), Some(10)),
        ("+16777216", None, Some(2)),
        ("1.2e101", None, None),
    ];

    for (num_str, digits, base) in tests {
        let mut label = num_str.to_string();
        if digits.is_some() || base.is_some() {
            match digits {
                Some(d) => label += &format!(" {}", d),
                None => label += " None",
            }
        }
        if let Some(b) = base {
            label += &format!(" {}", b);
        }
        let result = suffize(num_str, digits, base.unwrap_or(10));
        println!("{} : {}", label, result);
    }
}
