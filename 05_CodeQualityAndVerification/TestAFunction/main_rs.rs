---
[dependencies]
---
// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
/// The core function: checks if a string is a palindrome.
/// In Rust, we work with &str (string slices) for efficiency.
fn is_palindrome(s: &str) -> bool {
    // We create an iterator over the characters, reverse it,
    // and collect it back into a new String to compare.
    let reversed_s: String = s.chars().rev().collect();
    s == reversed_s
}

/// A simple test function
fn test_palindrome() {
    // Define test cases as a vector of tuples (input, expected)
    let test_cases: Vec<(&str, bool)> = vec![
        ("", true),
        ("a", true),
        ("aa", true),
        ("baa", false),
        ("baab", true),
        ("ba_ab", true),
        ("ba_ ab", false),
        ("ba _ ab", true),
        ("abab", false),
    ];

    for (input_str, expected) in test_cases {
        let result = is_palindrome(input_str);
        // assert_eq! is the standard way to test in Rust
        assert_eq!(
            result, expected,
            "is_palindrome('{}') returned {}, expected {}",
            input_str, result, expected
        );
    }

    // Additional tests for long strings
    let repeat_count = 1 << 15; // 2^15 = 32768

    // Rust's equivalent to .repeat()
    let x = "ab".repeat(repeat_count);

    assert_eq!(x.len(), 65536, "Length of x is {}, expected 65536", x.len());

    let x_reversed: String = x.chars().rev().collect();
    let long_palindrome = format!("{}{}", x, x_reversed);

    assert!(
        is_palindrome(&long_palindrome),
        "is_palindrome failed for long palindrome of length {}",
        long_palindrome.len()
    );

    assert_eq!(
        long_palindrome.len(),
        131072,
        "Length of long palindrome is {}, expected 131072",
        long_palindrome.len()
    );

    println!("All tests passed!");
}

fn main() {
    test_palindrome();
}
