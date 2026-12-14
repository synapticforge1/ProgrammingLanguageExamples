// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const String PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
fn void minstd_shuffle(char[] chars)
{
    ulong state = 1;
    for (int i = (int)chars.len - 1; i > 0; i--)
    {
        state = state * 48271 % 2147483647;
        int j = (int)(state % (ulong)(i + 1));
        char t = chars[i];
        chars[i] = chars[j];
        chars[j] = t;
    }
}

fn int index_of(String s, char c)
{
    foreach (i, x : s)
    {
        if (x == c) return (int)i;
    }
    return -1;
}

fn void encode(String plaintext, String key, char[] out)
{
    foreach (i, c : plaintext) out[i] = key[index_of(PRINTABLE, c)];
}

fn void decode(String ciphertext, String key, char[] out)
{
    foreach (i, c : ciphertext) out[i] = PRINTABLE[index_of(key, c)];
}

fn void main()
{
    char[100] example_key;
    foreach (i, c : PRINTABLE) example_key[i] = c;
    minstd_shuffle(&example_key);
    String key = (String)&example_key;

    String original = "A simple example.";
    char[17] encoded_buf;
    char[17] decoded_buf;
    encode(original, key, &encoded_buf);
    String encoded = (String)&encoded_buf;
    decode(encoded, key, &decoded_buf);
    String decoded = (String)&decoded_buf;

    io::print("The original is: ");
    io::print(original);
    io::print("\nEncoding it with the key: ");
    io::print(key);
    io::print("\nGives: ");
    io::print(encoded);
    io::print("\nDecoding it by the same key gives: ");
    io::print(decoded);
    io::print("\n");
}
