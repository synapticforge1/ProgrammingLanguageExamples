// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala is statically typed: example1 cannot refer to a string later, so a second variable holds "goodbye".
void main() {
    int example1 = 3;
    double example2 = 3.0;
    bool example3 = true;
    string example4 = "hello";
    print("%d %.1f %s %s\n", example1, example2, example3 ? "True" : "False", example4);

    string example1_text = "goodbye";
    print("%s %.1f %s %s\n", example1_text, example2, example3 ? "True" : "False", example4);
}
