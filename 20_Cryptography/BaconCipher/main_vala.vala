// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Maps successively from 'a' to 'z' plus ' ' (index 26) to denote any non-letter.
const string[] codes = {
    "AAAAA", "AAAAB", "AAABA", "AAABB", "AABAA",
    "AABAB", "AABBA", "AABBB", "ABAAA", "ABAAB",
    "ABABA", "ABABB", "ABBAA", "ABBAB", "ABBBA",
    "ABBBB", "BAAAA", "BAAAB", "BAABA", "BAABB",
    "BABAA", "BABAB", "BABBA", "BABBB", "BBAAA",
    "BBAAB", "BBBAA"
};

string get_code (char c) {
    if (c >= 'a' && c <= 'z') return codes[c - 'a'];
    return codes[26];
}

char get_char (string code) {
    if (code == codes[26]) return ' ';
    for (int i = 0; i < 26; i++) {
        if (codes[i] == code) return (char) ('a' + i);
    }
    return '?';
}

string bacon_encode (string plain_text, string message) {
    var sb = new StringBuilder ();
    string pt = plain_text.down ();
    for (int i = 0; i < pt.length; i++) {
        sb.append (get_code (pt[i]));
    }
    string et = sb.str;

    // 'A's to be in lower case, 'B's in upper case
    string mg = message.down ();
    var res = new StringBuilder ();
    int count = 0;
    for (int i = 0; i < mg.length; i++) {
        char c = mg[i];
        if (c >= 'a' && c <= 'z') {
            if (et[count] == 'A') res.append_c (c);
            else res.append_c ((char) (c - 32)); // upper case equivalent
            count++;
            if (count == et.length) break;
        } else {
            res.append_c (c);
        }
    }
    return res.str;
}

string bacon_decode (string cipher_text) {
    var sb = new StringBuilder ();
    for (int i = 0; i < cipher_text.length; i++) {
        char c = cipher_text[i];
        if (c >= 'a' && c <= 'z') sb.append_c ('A');
        else if (c >= 'A' && c <= 'Z') sb.append_c ('B');
    }
    string et = sb.str;

    var res = new StringBuilder ();
    for (int i = 0; i + 5 <= et.length; i += 5) {
        res.append_c (get_char (et.substring (i, 5)));
    }
    return res.str;
}

void main () {
    string plain_text = "the quick brown fox jumps over the lazy dog";
    string message = "bacon's cipher is a method of steganography created by francis bacon. " +
        "this task is to implement a program for encryption and decryption of " +
        "plaintext using the simple alphabet of the baconian cipher or some " +
        "other kind of representation of this alphabet (make anything signify anything). " +
        "the baconian alphabet may optionally be extended to encode all lower " +
        "case characters individually and/or adding a few punctuation characters " +
        "such as the space.";
    string cipher_text = bacon_encode (plain_text, message);
    print ("Cipher text ->\n%s\n", cipher_text);
    string hidden_text = bacon_decode (cipher_text);
    print ("\nHidden text ->\n%s\n", hidden_text);
}
