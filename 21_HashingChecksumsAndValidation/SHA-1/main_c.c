// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (SHA-1_c.c), adapted to the shared test data. It called OpenSSL SHA1(), which is not available under zig run, so SHA-1 is written by hand here (after the Rosetta Code C++ solution). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define SHA_DIGEST_LENGTH 20

static uint32_t rotl(uint32_t x, int n) { return (x << n) | (x >> (32 - n)); }

static void SHA1(const unsigned char *msg, size_t len, unsigned char *result)
{
  uint32_t state[5] = {0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0};
  size_t total = ((len + 9 + 63) / 64) * 64;
  unsigned char *bytes = calloc(total, 1);
  memcpy(bytes, msg, len);
  bytes[len] = 0x80;
  uint64_t bits = (uint64_t)len * 8;
  for (int i = 0; i < 8; i++) bytes[total - 1 - i] = (unsigned char)(bits >> (8 * i));

  for (size_t blk = 0; blk < total / 64; blk++) {
    uint32_t w[80];
    for (int j = 0; j < 16; j++) {
      const unsigned char *p = bytes + blk * 64 + j * 4;
      w[j] = ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | p[3];
    }
    for (int j = 16; j < 80; j++) w[j] = rotl(w[j-3] ^ w[j-8] ^ w[j-14] ^ w[j-16], 1);

    uint32_t a = state[0], b = state[1], c = state[2], d = state[3], e = state[4];
    for (int j = 0; j < 80; j++) {
      uint32_t f, k;
      switch (j / 20) {
        case 0:  f = (b & c) | (~b & d);            k = 0x5a827999; break;
        case 1:  f = b ^ c ^ d;                     k = 0x6ed9eba1; break;
        case 2:  f = (b & c) | (b & d) | (c & d);   k = 0x8f1bbcdc; break;
        default: f = b ^ c ^ d;                     k = 0xca62c1d6; break;
      }
      uint32_t temp = rotl(a, 5) + f + e + k + w[j];
      e = d; d = c; c = rotl(b, 30); b = a; a = temp;
    }
    state[0] += a; state[1] += b; state[2] += c; state[3] += d; state[4] += e;
  }
  free(bytes);
  for (int i = 0; i < 20; i++) result[i] = (unsigned char)(state[i / 4] >> (24 - (i % 4) * 8));
}

int main()
{
  int i;
  unsigned char result[SHA_DIGEST_LENGTH];
  const char *string = "Ars longa, vita brevis";

  SHA1((const unsigned char *)string, strlen(string), result);

  for(i = 0; i < SHA_DIGEST_LENGTH; i++)
    printf("%02x", result[i]);
  printf("\n");

  return EXIT_SUCCESS;
}
