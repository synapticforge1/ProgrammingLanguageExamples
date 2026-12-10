// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC version needs OpenMP and OpenSSL; this one uses POSIX threads and a hand-written SHA-256 (one block).
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <pthread.h>

static const char *hashes[3] = {
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
};
static uint32_t targets[3][8];
static char found[3][6];     // found[i] is the password for hash i; each slot is written by one thread only

static const uint32_t K[64] = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
};

#define ROR(x, n) (((x) >> (n)) | ((x) << (32 - (n))))

// SHA-256 of a 5-byte message: the padded message is a single 64-byte block.
static void sha256_5(const unsigned char *msg, uint32_t out[8]) {
    uint32_t w[64];
    memset(w, 0, 16 * sizeof(uint32_t));
    w[0] = (uint32_t)msg[0] << 24 | (uint32_t)msg[1] << 16 | (uint32_t)msg[2] << 8 | msg[3];
    w[1] = (uint32_t)msg[4] << 24 | 0x80u << 16;
    w[15] = 40;  // message length in bits
    for (int i = 16; i < 64; i++) {
        uint32_t s0 = ROR(w[i - 15], 7) ^ ROR(w[i - 15], 18) ^ (w[i - 15] >> 3);
        uint32_t s1 = ROR(w[i - 2], 17) ^ ROR(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = w[i - 16] + s0 + w[i - 7] + s1;
    }
    uint32_t a = 0x6a09e667, b = 0xbb67ae85, c = 0x3c6ef372, d = 0xa54ff53a;
    uint32_t e = 0x510e527f, f = 0x9b05688c, g = 0x1f83d9ab, h = 0x5be0cd19;
    for (int i = 0; i < 64; i++) {
        uint32_t t1 = h + (ROR(e, 6) ^ ROR(e, 11) ^ ROR(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
        uint32_t t2 = (ROR(a, 2) ^ ROR(a, 13) ^ ROR(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
        h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
    }
    out[0] = a + 0x6a09e667; out[1] = b + 0xbb67ae85; out[2] = c + 0x3c6ef372; out[3] = d + 0xa54ff53a;
    out[4] = e + 0x510e527f; out[5] = f + 0x9b05688c; out[6] = g + 0x1f83d9ab; out[7] = h + 0x5be0cd19;
}

static void *worker(void *arg) {
    unsigned char pw[6] = { 'a' + (int)(intptr_t)arg, 'a', 'a', 'a', 'a', '\0' };
    uint32_t digest[8];
    for (pw[1] = 'a'; pw[1] <= 'z'; pw[1]++)
        for (pw[2] = 'a'; pw[2] <= 'z'; pw[2]++)
            for (pw[3] = 'a'; pw[3] <= 'z'; pw[3]++)
                for (pw[4] = 'a'; pw[4] <= 'z'; pw[4]++) {
                    sha256_5(pw, digest);
                    for (int t = 0; t < 3; t++)
                        if (memcmp(digest, targets[t], sizeof digest) == 0)
                            memcpy(found[t], pw, 6);
                }
    return NULL;
}

int main(void) {
    for (int t = 0; t < 3; t++)
        for (int i = 0; i < 8; i++) {
            unsigned int x;
            sscanf(&hashes[t][i * 8], "%8x", &x);
            targets[t][i] = x;
        }
    pthread_t threads[26];
    for (int a = 0; a < 26; a++)
        pthread_create(&threads[a], NULL, worker, (void *)(intptr_t)a);
    for (int a = 0; a < 26; a++)
        pthread_join(threads[a], NULL);
    // Print in the task's hash order, not in the order the threads finish.
    for (int t = 0; t < 3; t++)
        if (found[t][0]) printf("%s => %s\n", found[t], hashes[t]);
    return 0;
}
