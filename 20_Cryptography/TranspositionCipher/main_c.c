// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
#include <stdio.h>
#include <string.h>

static void encrypt_transposition(int key, const char *message, char *out) {
    char padded[256];
    int n = 0;
    for (const char *p = message; *p; p++) {
        if (*p != ' ') padded[n++] = *p;
    }
    int rows = (n + key - 1) / key;
    while (n < rows * key) padded[n++] = 'X';
    int k = 0;
    for (int col = 0; col < key; col++)
        for (int row = 0; row < rows; row++)
            out[k++] = padded[col + row * key];
    out[k] = '\0';
}

static void decrypt_transposition(int key, const char *ciphertext, char *out) {
    int n = (int)strlen(ciphertext);
    int rows = (n + key - 1) / key;
    int idx = 0;
    for (int col = 0; col < key; col++)
        for (int row = 0; row < rows; row++) {
            int index = col + row * key;
            if (idx < n) out[index] = ciphertext[idx++];
        }
    out[n] = '\0';
}

int main(void) {
    int key = 4;
    const char *original = "MEETMEATTHEPARK";
    char encrypted[256], decrypted[256];
    encrypt_transposition(key, original, encrypted);
    decrypt_transposition(key, encrypted, decrypted);
    printf("Key:       %d\n", key);
    printf("Original:  %s\n", original);
    printf("Encrypted: %s\n", encrypted);
    printf("Decrypted: %s\n", decrypted);
    return 0;
}
