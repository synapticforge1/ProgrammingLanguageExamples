// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>

#define Hi std::printf("Hi There.\n");

// #pragma pack changes struct padding until the matching pop.
#pragma pack(push, 1)
struct Packed { char c; int i; };
#pragma pack(pop)
struct Padded { char c; int i; };

// C++ attributes are the portable form of compiler directives.
[[nodiscard]] static int twice(int x) { return 2 * x; }
[[maybe_unused]] static int unused_helper() { return 0; }
[[deprecated("use twice")]] static int old_twice(int x) { return x + x; }

int main() {
    Hi
#ifdef __cplusplus
    std::printf("__cplusplus is defined: %ld\n", (long)__cplusplus);
#endif
#ifdef Hi
#undef Hi
#endif
#ifndef Hi
    std::printf("Hi was undefined again\n");
#endif
    std::printf("sizeof(Packed) = %d\n", (int)sizeof(Packed));
    std::printf("sizeof(Padded) = %d\n", (int)sizeof(Padded));
    std::printf("twice(21) = %d\n", twice(21));
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    std::printf("old_twice(21) = %d (deprecation warning silenced by pragma)\n", old_twice(21));
#pragma clang diagnostic pop
    return 0;
}
