// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>

int main() {
    std::printf("\033[?1049h\033[H\n");
    std::printf("Alternate buffer!\n");
    for (int i = 5; i; i--) {
        std::printf("Going back in: %d\n", i);
    }
    std::printf("\033[?1049l\n");
    return 0;
}
