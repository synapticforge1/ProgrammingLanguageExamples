---
[dependencies]
---
// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn lex_order(n: i32) -> Vec<String> {
    let (first, last) = if n < 1 { (n, 1) } else { (1, n) };
    let mut result: Vec<String> = (first..=last).map(|x| x.to_string()).collect();

    // Sort the decimal strings (lexicographic, byte order)
    result.sort();

    result
}

fn main() {
    println!("In lexicographical order:\n");
    let test_cases = vec![0, 5, 13, 21, -22];

    for n in test_cases {
        let result = lex_order(n);
        println!("{:3}: [{}]", n, result.join(", "));
    }
}
