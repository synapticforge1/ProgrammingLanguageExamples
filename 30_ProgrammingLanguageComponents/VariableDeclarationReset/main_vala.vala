// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    int[] s = {1, 2, 2, 3, 4, 4, 5};

    // There is no output as 'prev' is created anew each time
    // around the loop and set to zero.
    for (int i = 0; i < s.length; ++i) {
        int curr = s[i];
        int prev = 0;
        if (i > 0 && curr == prev) print("%d\n", i);
        prev = curr;
    }

    // Now 'gprev' is used and reassigned
    // each time around the loop producing the desired output.
    int gprev = 0;
    for (int i = 0; i < s.length; ++i) {
        int curr = s[i];
        if (i > 0 && curr == gprev) print("%d\n", i);
        gprev = curr;
    }
}
