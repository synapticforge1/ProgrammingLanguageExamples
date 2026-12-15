// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>
#include <string>

int main()
{
    // char32_t holds one code point per element, so the last element is the last code point
    std::u32string u = U"abcdé";
    std::printf("%d\n", (int)u.back());
    return 0;
}
