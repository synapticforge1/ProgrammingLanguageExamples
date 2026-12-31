// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream> // required for debug code in main() only
#include <iomanip>  // required for debug code in main() only
#include <string>

std::string soundex( char const* s )
{
    // Note (ARM and RISC-V Linux): plain char is unsigned there and cannot hold -1, so the table is signed char.
    static signed char const code[] = { 0, -1,  1,  2,  3, -1,  1,  2,  0, -1,  2,  2,  4,  5,  5, -1,  1,  2,  6,  2,  3, -1,  1,  0,  2,  0,  2,  0,  0,  0,  0,  0 };

    if( !s || !*s )
        return std::string();

    std::string out( "0000" );
    out[0] = (*s >= 'a' && *s <= 'z') ? *s - ('a' - 'A') : *s;
    ++s;

    signed char prev = code[out[0] & 0x1F]; // first letter, though not coded, can still affect next letter: Pfister
    for( unsigned i = 1; *s && i < 4; ++s )
    {
        if( (*s & 0xC0) != 0x40 ) // process only letters in range [0x40 - 0x7F]
            continue;
        auto const c = code[*s & 0x1F];
        if( c == prev )
            continue;

        if( c == -1 )
            prev = 0;    // vowel as separator
        else if( c )
        {
            out[i] = c + '0';
            ++i;
            prev = c;
        }
    }
    return out;
}

int main()
{
    static char const * const names[][2] =
    {
        {"Ashcraft",  "A261"},
        {"Ashcroft",  "A261"},
        {"Gauss",     "G200"},
        {"Ghosh",     "G200"},
        {"Hilbert",   "H416"},
        {"Heilbronn", "H416"},
        {"Lee",       "L000"},
        {"Lloyd",     "L300"},
        {"Moses",     "M220"},
        {"Pfister",   "P236"},
        {"Robert",    "R163"},
        {"Rupert",    "R163"},
        {"Rubin",     "R150"},
        {"Tymczak",   "T522"},
        {"Soundex",   "S532"},
        {"Example",   "E251"}
    };

    for( auto const& name : names )
    {
        auto const sdx = soundex( name[0] );
        std::cout << std::left << std::setw( 9 ) << name[0] << " -> " << name[1] << " -> " << (sdx == name[1] ? "true" : "false") << "\n";
    }
    return 0;
}
