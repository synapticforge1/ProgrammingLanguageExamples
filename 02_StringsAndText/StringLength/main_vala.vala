// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    string[] strings = { "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" };
    foreach (string s in strings) {
        // s.length is the byte length; s.char_count() counts code points
        stdout.printf("%s: %d bytes, %ld characters\n", s, s.length, s.char_count());
    }
}
