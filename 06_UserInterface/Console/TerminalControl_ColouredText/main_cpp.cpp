// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output (std::cout of \033[ sequences). See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
#include <iostream>
#include <string>

int main() {
  const std::string reset = "\033[0m";
  std::cout << "\033[31m" << "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" << reset << '\n';
  std::cout << "\033[44m" << "\033[33m" << "What a cute console!" << reset << '\n';
  std::cout << "This is an \033[1mimportant\033[22m word" << reset << '\n';
  std::cout << "\033[33m" << "Rosetta Code!" << reset << '\n';
  std::cout << "\033[36m" << "Rosetta Code!" << reset << '\n';
  std::cout << "\033[32m" << "Rosetta Code!" << reset << '\n';
  std::cout << "\033[35m" << "Rosetta Code!" << reset << '\n';
  std::cout << "\033[43m" << "\033[34m" << "\033[1m" << std::string(40, ' ') << " == Good Bye!" << reset << '\n';
}
