// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void compare_str(string a, string b) {
    print("\n");
    if (a < b) print("'%s' is strictly less than '%s'\n", a, b);
    if (a <= b) print("'%s' is less than or equal to '%s'\n", a, b);
    if (a > b) print("'%s' is strictly greater than '%s'\n", a, b);
    if (a >= b) print("'%s' is greater than or equal to '%s'\n", a, b);
    if (a == b) print("'%s' is equal to '%s'\n", a, b);
    if (a != b) print("'%s' is not equal to '%s'\n", a, b);
}

void compare_int(int a, int b) {
    print("\n");
    if (a < b) print("%d is strictly less than %d\n", a, b);
    if (a <= b) print("%d is less than or equal to %d\n", a, b);
    if (a > b) print("%d is strictly greater than %d\n", a, b);
    if (a >= b) print("%d is greater than or equal to %d\n", a, b);
    if (a == b) print("%d is equal to %d\n", a, b);
    if (a != b) print("%d is not equal to %d\n", a, b);
}

void main() {
    compare_str("YUP", "YUP");
    compare_str("BALL", "BELL");
    compare_str("24", "123");
    compare_int(24, 123);
    compare_int(5, 5);
}
