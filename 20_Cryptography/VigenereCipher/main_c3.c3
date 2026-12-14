// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// Vigenere over the letters of text only: upper-cased, everything else discarded.
// sign is 1 to encrypt and -1 to decrypt.
fn String vigenere(String text, String key, int sign)
{
    char[] out = mem::new_array(char, text.len);
    usz n = 0;
    usz j = 0;
    foreach (ch : text)
    {
        int c = ch;
        if (c >= 'a' && c <= 'z') c -= 32;
        if (c < 'A' || c > 'Z') continue;
        int shift = (key[j] - 'A') * sign;
        out[n++] = (char)(((c - 'A' + shift + 26) % 26) + 'A');
        j = (j + 1) % (usz)key.len;
    }
    return (String)out[:n];
}

fn void main()
{
    String key = "VIGENERECIPHER";
    String text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";
    String encrypted = vigenere(text, key, 1);
    String decrypted = vigenere(encrypted, key, -1);
    io::printfn("%s", text);
    io::printfn("Encrypted: %s", encrypted);
    io::printfn("Decrypted: %s", decrypted);
}
