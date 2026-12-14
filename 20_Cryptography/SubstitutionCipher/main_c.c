// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_py.py (the Rosetta Code C solution shifts the characters of a file by a fixed offset and cannot show a key substitution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

static const char PRINTABLE[] = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

/* shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647) */
static void minstd_shuffle(char *chars, int n) {
    unsigned long long state = 1;
    for (int i = n - 1; i > 0; i--) {
        state = state * 48271ULL % 2147483647ULL;
        int j = (int)(state % (unsigned long long)(i + 1));
        char t = chars[i];
        chars[i] = chars[j];
        chars[j] = t;
    }
}

static void encode(const char *plaintext, const char *key, char *out) {
    size_t i = 0;
    for (; plaintext[i]; i++) out[i] = key[strchr(PRINTABLE, plaintext[i]) - PRINTABLE];
    out[i] = 0;
}

static void decode(const char *ciphertext, const char *key, char *out) {
    size_t i = 0;
    for (; ciphertext[i]; i++) out[i] = PRINTABLE[strchr(key, ciphertext[i]) - key];
    out[i] = 0;
}

int main(void) {
    char example_key[sizeof PRINTABLE];
    memcpy(example_key, PRINTABLE, sizeof PRINTABLE);
    minstd_shuffle(example_key, (int)strlen(PRINTABLE));

    const char *original = "A simple example.";
    char encoded[64], decoded[64];
    encode(original, example_key, encoded);
    decode(encoded, example_key, decoded);

    printf("The original is: %s\n", original);
    printf("Encoding it with the key: %s\n", example_key);
    printf("Gives: %s\n", encoded);
    printf("Decoding it by the same key gives: %s\n", decoded);
    return 0;
}
