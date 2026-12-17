// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Rust is statically typed: example1 cannot change type, so the name is shadowed by a new variable holding "goodbye".
fn main() {
    let example1: i32 = 3; // RC: let var05: i8 = 5; // Type annotation + Initialization
    let example2: f64;     // RC: let var02: u32; // The compiler will check if a value is assigned before use
    let example3 = true;
    let example4 = "hello";
    example2 = 3.0;        // RC: var02 = 9u32; // Assigning after declaration
    println!("{} {:?} {} {}", example1, example2, if example3 { "True" } else { "False" }, example4);

    let example1 = "goodbye"; // shadowing: a new variable of another type with the same name
    println!("{} {:?} {} {}", example1, example2, if example3 { "True" } else { "False" }, example4);
}
