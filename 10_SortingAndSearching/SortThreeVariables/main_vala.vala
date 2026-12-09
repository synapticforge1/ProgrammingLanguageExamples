// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sort3_str(ref string x, ref string y, ref string z) {
    string t;
    if (strcmp(x, y) > 0) { t = x; x = y; y = t; }
    if (strcmp(y, z) > 0) { t = y; y = z; z = t; }
    if (strcmp(x, y) > 0) { t = x; x = y; y = t; }
}

void sort3_int(ref int x, ref int y, ref int z) {
    int t;
    if (x > y) { t = x; x = y; y = t; }
    if (y > z) { t = y; y = z; z = t; }
    if (x > y) { t = x; x = y; y = t; }
}

void main() {
    string sx = "lions, tigers, and";
    string sy = "bears, oh my!";
    string sz = "(from the \"Wizard of OZ\")";
    print("Before: x = %s; y = %s; z = %s\n", sx, sy, sz);
    sort3_str(ref sx, ref sy, ref sz);
    print("After:  x = %s; y = %s; z = %s\n", sx, sy, sz);

    int x = 77444, y = -12, z = 0;
    print("Before: x = %d; y = %d; z = %d\n", x, y, z);
    sort3_int(ref x, ref y, ref z);
    print("After:  x = %d; y = %d; z = %d\n", x, y, z);
}
