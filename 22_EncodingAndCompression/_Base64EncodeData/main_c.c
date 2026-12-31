// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (the saved rsc/favicon.ico, one unwrapped line; no resolv.h or mmap, so it works under Zig/Windows). See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

int main(void) {
  const char *alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        "abcdefghijklmnopqrstuvwxyz"
        "0123456789+/";
  FILE *fin = fopen("rsc/favicon.ico", "rb");
  if (fin == NULL)
    return 1;

  unsigned char c[4];
  size_t len;
  unsigned long u;

  while ((len = fread(c, 1, 3, fin)) > 0) {
    for (size_t i = len; i < 3; i++) c[i] = 0;
    u = (unsigned long)c[0] << 16 | (unsigned long)c[1] << 8 | (unsigned long)c[2];

    putchar(alpha[u >> 18]);
    putchar(alpha[u >> 12 & 63]);
    putchar(len < 2 ? '=' : alpha[u >> 6 & 63]);
    putchar(len < 3 ? '=' : alpha[u & 63]);
  }
  putchar('\n');

  fclose(fin);
  return 0;
}
