// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void show (string s) {
    stdout.printf ("'%s'\n", s.escape ());
}

void main () {
    string s = " \t \r \n String with spaces  \t  \r  \n  ";
    show (s);
    string s_chug = s.chug ();
    show (s_chug);
    string s_chomp = s.chomp ();
    show (s_chomp);
    string s_strip = s.strip ();
    show (s_strip);
}
