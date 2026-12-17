// Rosetta Code: Terminal control/Inverse video - https://rosettacode.org/wiki/Terminal_control/Inverse_video
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>

int main() {
    std::printf("\033[7mReversed\033[m Normal\n");
    return 0;
}
