// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (the table is replaced by one line per value; to_binary shows all 32 bits; twos_complement works on uint32_t so INT_MIN does not overflow). See ATTRIBUTION.md.
#include <bitset>
#include <cstdint>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

std::string to_binary(const uint32_t number) {
    std::stringstream stream;
    stream << std::bitset<32>(number);
    return stream.str();
}

uint32_t twos_complement(const uint32_t number) {
    return ~number + 1;
}

int main() {
    std::vector<int32_t> examples = { 0, 1, -1, 42, -42, 2147483647, INT32_MIN };

    for ( const int32_t& example : examples ) {
        uint32_t bits = static_cast<uint32_t>(example);
        uint32_t plus_one = twos_complement(bits);
        std::cout << "n=" << example << " bits=" << to_binary(bits) << " flipped=" << to_binary(~bits)
                  << " plus_one=" << to_binary(plus_one) << " result=" << static_cast<int32_t>(plus_one) << "\n";
    }
}
