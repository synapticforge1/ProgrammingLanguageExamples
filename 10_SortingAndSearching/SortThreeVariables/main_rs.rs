// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    let mut array = ["lions, tigers, and", "bears, oh my!", "(from the \"Wizard of OZ\")"];
    println!("Before: x = {}; y = {}; z = {}", array[0], array[1], array[2]);
    array.sort();
    println!("After:  x = {}; y = {}; z = {}", array[0], array[1], array[2]);

    let mut array = [77444, -12, 0];
    println!("Before: x = {}; y = {}; z = {}", array[0], array[1], array[2]);
    array.sort();
    println!("After:  x = {}; y = {}; z = {}", array[0], array[1], array[2]);
}
