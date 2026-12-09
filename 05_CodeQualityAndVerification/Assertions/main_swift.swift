// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// assert is not checked in -O builds (verify uses swiftc -O); precondition(a == 42) would be.
var a = 42
//...input or change a here
assert(a == 42) // aborts program when a is not 42
assert(a == 42, "Error message") // aborts program
       // when a is not 42 with "Error message" for the message
       // the error message must be a static string
print("Assertion passed: the value is 42")
