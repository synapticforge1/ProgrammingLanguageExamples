// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to run as the Query process. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
#include <cstring>
#include <iostream>

extern "C" int Query(char *Data, size_t *Length) {
  const char *message = "Here am I";
  size_t n = std::strlen(message);
  if (n <= *Length) {
    std::memcpy(Data, message, n);
    *Length = n;
    return 1;
  }
  return 0;
}

int main() {
  size_t size;
  char buffer[1024];
  if (!(std::cin >> size)) return 0;
  if (Query(buffer, &size)) std::cout.write(buffer, size) << '\n';
}
