// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main(){
    x := 42
    assert x == 42 // Fine
    // assert x == 43 // Fails: prints the left and right values, then panics
    println('Assertion passed: the value is 42')
}
