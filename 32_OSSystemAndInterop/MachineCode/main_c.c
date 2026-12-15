// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for x64 Windows (D40): VirtualAlloc and the Windows x64 calling convention. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <windows.h>

int test(int a, int b)
{
  /*
       mov EAX, ECX
       add EAX, EDX
       ret
  */
  unsigned char code[] = {0x89, 0xC8, 0x01, 0xD0, 0xC3};
  void *buf;
  int c;
  /* copy code to executable buffer */
  buf = VirtualAlloc(NULL, sizeof(code), MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
  if (!buf) return -1;
  memcpy(buf, code, sizeof(code));
  /* run code */
  c = ((int (*)(int, int))buf)(a, b);
  /* free buffer */
  VirtualFree(buf, 0, MEM_RELEASE);
  return c;
}

int main(void)
{
  printf("%d\n", test(7, 12));
  return 0;
}
