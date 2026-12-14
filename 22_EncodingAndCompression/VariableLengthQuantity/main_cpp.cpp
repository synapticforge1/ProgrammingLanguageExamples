// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

std::vector<uint8_t> to_seq(uint64_t x) {
    int i;
    for (i = 9; i > 0; i--) {
        if (x & 127ULL << i * 7) {
            break;
        }
    }

    std::vector<uint8_t> out;
    for (int j = 0; j <= i; j++) {
        out.push_back(((x >> ((i - j) * 7)) & 127) | 128);
    }
    out[i] ^= 128;
    return out;
}

uint64_t from_seq(const std::vector<uint8_t> &seq) {
    uint64_t r = 0;

    for (auto b : seq) {
        r = (r << 7) | (b & 127);
    }

    return r;
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
std::string octet_bits(unsigned b) {
    std::string s;
    for (int k = 7; k >= 0; k--) s += ((b >> k) & 1) ? '1' : '0';
    return s;
}

std::string bin_str(uint64_t x) {
    int n = 1;
    while (n < 8 && (x >> (8 * n))) n++;
    std::string s;
    for (int i = n - 1; i >= 0; i--) {
        if (i != n - 1) s += '_';
        s += octet_bits((unsigned)((x >> (8 * i)) & 255));
    }
    return s;
}

// Most significant group first, continuation flag set on all but the first octet.
std::string vlq_str(const std::vector<uint8_t> &seq) {
    std::string s;
    for (size_t i = 0; i < seq.size(); i++) {
        if (i != 0) s += '_';
        s += octet_bits((seq[i] & 127u) | (i ? 128u : 0u));
    }
    return s;
}

int main() {
    std::vector<uint64_t> src{ 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };

    for (auto x : src) {
        auto s = to_seq(x);
        std::printf("int: %7llu bin: %26s vlq: %35s vlq->int: %7llu\n",
                    (unsigned long long)x, bin_str(x).c_str(), vlq_str(s).c_str(),
                    (unsigned long long)from_seq(s));
    }

    return 0;
}
