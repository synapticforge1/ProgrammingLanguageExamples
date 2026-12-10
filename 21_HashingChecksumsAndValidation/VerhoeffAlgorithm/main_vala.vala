// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int[,] MULTIPLICATION_TABLE = {
    {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
    {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
    {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
    {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
    {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
    {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
    {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
    {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
    {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
    {9, 8, 7, 6, 5, 4, 3, 2, 1, 0}
};

const int[] INV = {0, 4, 3, 2, 1, 5, 6, 7, 8, 9};

const int[,] PERMUTATION_TABLE = {
    {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
    {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
    {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
    {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
    {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
    {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
    {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
    {7, 0, 4, 6, 9, 1, 3, 2, 5, 8}
};

// Validation: returns 1 if the last digit of n is a correct check digit, else 0.
// Check digit mode: returns the check digit for n. n is a digit string (any length).
int verhoeff_checksum (string n, bool validate, bool terse, bool verbose) {
    if (verbose) {
        print ("\n%s calculations for %s:\n\n i  ni  p[i,ni]   c\n------------------\n",
               validate ? "Validation" : "Check digit", n);
    }
    int c = 0;
    string dig = validate ? n : n + "0";
    int len = dig.length;
    for (int i = 0; i < len; i++) {
        int ni = dig[len - 1 - i] - '0';
        int p = PERMUTATION_TABLE[i % 8, ni];
        c = MULTIPLICATION_TABLE[c, p];
        if (verbose) {
            print ("%2d  %d      %d    %d\n", i, ni, p, c);
        }
    }
    if (verbose && !validate) {
        print ("\ninv(%d) = %d\n", c, INV[c]);
    }
    if (!terse) {
        if (validate) {
            print ("\nThe validation for '%s' is %s.\n", n, c == 0 ? "correct" : "incorrect");
        } else {
            print ("\nThe check digit for '%s' is %d.\n", n, INV[c]);
        }
    }
    return validate ? (c == 0 ? 1 : 0) : INV[c];
}

void main () {
    verhoeff_checksum ("236", false, false, true);
    verhoeff_checksum ("2363", true, false, true);
    verhoeff_checksum ("2369", true, false, true);
    verhoeff_checksum ("12345", false, false, true);
    verhoeff_checksum ("123451", true, false, true);
    verhoeff_checksum ("123459", true, false, true);
    verhoeff_checksum ("123456789012", false, false, false);
    verhoeff_checksum ("1234567890120", true, false, false);
    verhoeff_checksum ("1234567890129", true, false, false);
}
