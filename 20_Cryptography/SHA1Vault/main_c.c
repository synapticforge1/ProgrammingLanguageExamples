// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py. C has no standard SHA-1, so it is written by hand (one block per message).
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static uint32_t rol(uint32_t x, int n) { return (x << n) | (x >> (32 - n)); }

// SHA-1 of a message shorter than 56 bytes (a single 64-byte block).
static void sha1(const unsigned char *msg, size_t len, unsigned char out[20]) {
    unsigned char block[64];
    uint32_t w[80];
    memset(block, 0, 64);
    memcpy(block, msg, len);
    block[len] = 0x80;
    uint64_t bits = (uint64_t)len * 8;
    for (int i = 0; i < 8; i++) block[63 - i] = (unsigned char)(bits >> (8 * i));
    for (int i = 0; i < 16; i++)
        w[i] = ((uint32_t)block[4 * i] << 24) | ((uint32_t)block[4 * i + 1] << 16) | ((uint32_t)block[4 * i + 2] << 8) | block[4 * i + 3];
    for (int i = 16; i < 80; i++) w[i] = rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
    uint32_t h[5] = {0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0};
    uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4];
    for (int i = 0; i < 80; i++) {
        uint32_t f, k;
        if (i < 20) { f = (b & c) | (~b & d); k = 0x5A827999; }
        else if (i < 40) { f = b ^ c ^ d; k = 0x6ED9EBA1; }
        else if (i < 60) { f = (b & c) | (b & d) | (c & d); k = 0x8F1BBCDC; }
        else { f = b ^ c ^ d; k = 0xCA62C1D6; }
        uint32_t t = rol(a, 5) + f + e + k + w[i];
        e = d; d = c; c = rol(b, 30); b = a; a = t;
    }
    h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e;
    for (int i = 0; i < 20; i++) out[i] = (unsigned char)(h[i / 4] >> (24 - 8 * (i % 4)));
}

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
static void sha1_xor(const unsigned char *data, size_t n, const char *key, unsigned char *out) {
    unsigned char mask[20];
    sha1((const unsigned char *)key, strlen(key), mask);
    for (size_t i = 0; i < n; i++) out[i] = data[i] ^ mask[i % 20];
}

int main(void) {
    const char *text = "Default Secret Message";
    const char *key = "standard-key";
    size_t n = strlen(text);
    unsigned char enc[64], dec[64];
    sha1_xor((const unsigned char *)text, n, key, enc);
    sha1_xor(enc, n, key, dec);
    dec[n] = 0;
    printf("Message:   %s\n", text);
    printf("Encrypted: ");
    for (size_t i = 0; i < n; i++) printf("%02x", enc[i]);
    printf("\n");
    printf("Decrypted: %s\n", dec);
    return 0;
}
