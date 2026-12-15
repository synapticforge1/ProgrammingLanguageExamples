// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    string sentence = "This is a string";

    try {
        Regex ends = new Regex("string$");
        if (ends.match(sentence)) {
            stdout.printf("Ends with string.\n");
        }

        Regex a = new Regex(" a ");
        sentence = a.replace(sentence, sentence.length, 0, " another ");
        stdout.printf("%s\n", sentence);
    } catch (RegexError e) {
        stderr.printf("%s\n", e.message);
    }
}
