// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to run as the Query process. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
#include <stdio.h>
#include <string.h>

int Query(char *Data, unsigned *Length) {
  const char *message = "Here am I";
  unsigned n = strlen(message);
  if (n <= *Length)
    return strncpy(Data, message, (size_t)n), *Length = n, 1;
  return 0;
}

int main(void) {
  unsigned Size;
  char Buffer[1024];
  if (scanf("%u", &Size) != 1) return 0;
  if (Query(Buffer, &Size))
    printf("%.*s\n", (int)Size, Buffer);
  return 0;
}
