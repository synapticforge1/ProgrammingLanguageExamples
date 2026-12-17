// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D17): the file held the delta_bearing placeholder; replaced by the Rosetta Code tuple-return solution.
fn addsub(x: i32, y: i32) -> (i32, i32) {
    (x + y, x - y)
}

fn main() {
    let (sum, difference) = addsub(33, 12);
    println!("33 + 12 = {}", sum);
    println!("33 - 12 = {}", difference);
}
