// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>

void cls() {
    std::printf("\33[2J\33[H");
}

int main() {
    cls();
    return 0;
}
