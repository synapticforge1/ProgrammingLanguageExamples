// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define NUMLETTERS 26

/* Vigenere over the letters of text only: upper-cased, everything else discarded.
   sign is 1 to encrypt and -1 to decrypt (the RC program's shift array, built on the fly). */
static void vigenere(const char *text, const char *key, int sign, char *out)
{
    size_t keylen = strlen(key), j = 0, n = 0;
    for (size_t i = 0; text[i] != '\0'; i++) {
        if (!isalpha((unsigned char)text[i]))
            continue;
        int shift = (toupper((unsigned char)key[j]) - 'A') * sign;
        out[n++] = (char)(((toupper((unsigned char)text[i]) + shift - 'A' + NUMLETTERS) % NUMLETTERS) + 'A');
        j = (j + 1) % keylen;
    }
    out[n] = '\0';
}

int main(void)
{
    const char *key = "VIGENERECIPHER";
    const char *text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!";
    char *encrypted = calloc(strlen(text) + 1, 1);
    char *decrypted = calloc(strlen(text) + 1, 1);

    vigenere(text, key, 1, encrypted);
    vigenere(encrypted, key, -1, decrypted);

    printf("%s\n", text);
    printf("Encrypted: %s\n", encrypted);
    printf("Decrypted: %s\n", decrypted);
    free(encrypted);
    free(decrypted);
    return 0;
}
