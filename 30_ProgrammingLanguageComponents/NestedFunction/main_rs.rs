// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn make_list(sep: &str) -> String {
    let mut counter = 0;
    let mut make_item = |label| {
        counter += 1;
        format!("{}{}{}", counter, sep, label)
    };
    format!(
        "{}\n{}\n{}",
        make_item("first"),
        make_item("second"),
        make_item("third")
    )
}

fn main() {
    println!("{}", make_list(". "))
}
