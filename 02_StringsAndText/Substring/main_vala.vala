// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
    string s = "abcdefgh";
    int n = 2;
    int m = 3;
    // start at n and go m letters (n counts from 1, so the offset is n - 1)
    string s_n_to_m = s[n-1:n-1+m];
    // start at n and go to end
    string s_n_to_end = s[n-1:s.length];
    // start at beginning and show all but last
    string s_notlast = s[0:s.length - 1];
    // start from known letter and then go m letters
    int index_of_d = s.index_of("d");
    string s_fromd_for_m = s[index_of_d:index_of_d + m];
    // start from known substring then go m letters
    int index_of_cd = s.index_of("cd");
    string s_fromcd_for_m = s[index_of_cd:index_of_cd + m];

    print("%s\n", s_n_to_m);
    print("%s\n", s_n_to_end);
    print("%s\n", s_notlast);
    print("%s\n", s_fromd_for_m);
    print("%s\n", s_fromcd_for_m);
}
