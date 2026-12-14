// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module main

// access array length
pub fn main() {
    arr := ["foo", "bar", "baz", "biff"]
    println("the array has ${arr.len} elements")
}
