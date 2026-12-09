// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn show(a: &[i32]) {
    let s: Vec<String> = a.iter().map(|n| n.to_string()).collect();
    println!("{}", s.join(" "));
}

fn main() {
    let mut a = vec![2, 4, 3, 1, 2];
    show(&a);
    a.sort();
    show(&a);
}
