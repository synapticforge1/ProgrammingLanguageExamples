// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    string[] words = { "knights", "socks", "brooms" };
    foreach (string s in words) {
        // remove first letter
        string s_first = s[1:s.length];
        // remove last letter
        string s_last = s[0:s.length - 1];
        // remove first and last letters
        string s_first_last = s[1:s.length - 1];
        print("['%s', '%s', '%s']\n", s_first, s_last, s_first_last);
    }
}
