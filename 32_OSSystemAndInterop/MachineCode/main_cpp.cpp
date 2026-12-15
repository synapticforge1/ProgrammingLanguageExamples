// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstring>
#include <print>
#include <windows.h>

int test(int a, int b)
{
  // mov EAX, ECX ; add EAX, EDX ; ret   (Windows x64: arguments in ECX, EDX)
  unsigned char code[] = {0x89, 0xC8, 0x01, 0xD0, 0xC3};
  void *buf = VirtualAlloc(nullptr, sizeof(code), MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
  if (!buf) return -1;
  std::memcpy(buf, code, sizeof(code));
  int c = reinterpret_cast<int (*)(int, int)>(buf)(a, b);
  VirtualFree(buf, 0, MEM_RELEASE);
  return c;
}

int main()
{
  std::println("{}", test(7, 12));
  return 0;
}
