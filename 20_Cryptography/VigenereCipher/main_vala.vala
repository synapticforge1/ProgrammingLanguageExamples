// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string vigenere(string text, string key, int sign) {
    var sb = new StringBuilder();
    int j = 0;
    for (int i = 0; i < text.length; i++) {
        char c = text[i].toupper();
        if (c < 'A' || c > 'Z')
            continue;
        int shift = (key[j] - 'A') * sign;
        sb.append_c((char) (((c - 'A' + shift + 26) % 26) + 'A'));
        j = (j + 1) % key.length;
    }
    return sb.str;
}

void main() {
    string key = "VIGENERECIPHER";
    string text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";
    string encrypted = vigenere(text, key, 1);
    string decrypted = vigenere(encrypted, key, -1);
    print("%s\n", text);
    print("Encrypted: %s\n", encrypted);
    print("Decrypted: %s\n", decrypted);
}
