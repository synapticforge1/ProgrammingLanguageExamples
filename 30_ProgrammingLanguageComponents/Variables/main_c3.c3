// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 is statically typed: example1 cannot refer to a string later, so a second variable holds "goodbye".
import std::io;

fn void main() {
    int example1 = 3;
    double example2 = 3.0;
    bool example3 = true;
    String example4 = "hello";
    io::printfn("%d %.1f %s %s", example1, example2, example3 ? "True" : "False", example4);

    String example1_text = "goodbye";
    io::printfn("%s %.1f %s %s", example1_text, example2, example3 ? "True" : "False", example4);
}
