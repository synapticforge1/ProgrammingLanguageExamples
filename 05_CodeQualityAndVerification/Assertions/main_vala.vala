// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    int a = 42;
    int b = 33;
    assert (a == 42);
    // assert (b == 42); // will break the program with "assertion failed" error
    print("Assertion passed: the value is %d\n", a);
}
