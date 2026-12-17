// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md. Vala returns several values through out parameters.
void addsub (int x, int y, out int sum, out int difference) {
    sum = x + y;
    difference = x - y;
}

void main () {
    int sum, difference;
    addsub (33, 12, out sum, out difference);
    print ("33 + 12 = %d\n", sum);
    print ("33 - 12 = %d\n", difference);
}
