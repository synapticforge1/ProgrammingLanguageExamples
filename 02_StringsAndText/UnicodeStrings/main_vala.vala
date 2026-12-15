// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code Vala solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
void main() {
    string u = "abcdé";
    // a Vala string is UTF-8 bytes; offset() moves by characters and get_char() decodes one
    unichar last = u.offset(u.char_count() - 1).get_char();
    stdout.printf("%d\n", (int) last);
}
