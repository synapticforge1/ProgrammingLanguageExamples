// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>

// code points: every byte except UTF-8 continuation bytes (10xxxxxx) starts one
static std::size_t char_length(const std::string &s)
{
    std::size_t n = 0;
    for (unsigned char c : s)
        if ((c & 0xC0) != 0x80)
            n++;
    return n;
}

int main()
{
    for (const std::string s : { "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" })
        std::cout << s << ": " << s.size() << " bytes, " << char_length(s) << " characters\n";
    return 0;
}
