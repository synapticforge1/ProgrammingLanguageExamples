// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_c.c (the Rosetta Code C++ solution needs the Poco library). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <array>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

using Digest = std::array<std::uint32_t, 4>;

static std::uint32_t rol(std::uint32_t v, int amt) {
    return (v << amt) | (v >> (32 - amt));
}

static std::uint32_t mixFunction(int round, const Digest& abcd) {
    switch (round) {
        case 0: return (abcd[1] & abcd[2]) | (~abcd[1] & abcd[3]);
        case 1: return (abcd[3] & abcd[1]) | (~abcd[3] & abcd[2]);
        case 2: return abcd[1] ^ abcd[2] ^ abcd[3];
        default: return abcd[2] ^ (abcd[1] | ~abcd[3]);
    }
}

static Digest md5(const std::string& msg) {
    static const int M[] = {1, 5, 3, 7};
    static const int O[] = {0, 1, 5, 0};
    static const int rots[4][4] = {{7, 12, 17, 22}, {5, 9, 14, 20}, {4, 11, 16, 23}, {6, 10, 15, 21}};

    std::uint32_t k[64];
    for (int i = 0; i < 64; i++)
        k[i] = (std::uint32_t)(std::fabs(std::sin(1.0 + i)) * 4294967296.0);

    Digest h = {0x67452301u, 0xEFCDAB89u, 0x98BADCFEu, 0x10325476u};

    std::size_t mlen = msg.size();
    std::size_t grps = 1 + (mlen + 8) / 64;
    std::vector<unsigned char> msg2(64 * grps, 0);
    for (std::size_t i = 0; i < mlen; i++) msg2[i] = (unsigned char)msg[i];
    msg2[mlen] = 0x80;
    std::uint64_t bits = 8ull * mlen;
    for (int i = 0; i < 8; i++) msg2[64 * grps - 8 + i] = (unsigned char)(bits >> (8 * i));

    for (std::size_t grp = 0; grp < grps; grp++) {
        std::uint32_t w[16];
        for (int i = 0; i < 16; i++) {
            const unsigned char* p = &msg2[grp * 64 + 4 * i];
            w[i] = p[0] | (p[1] << 8) | (p[2] << 16) | ((std::uint32_t)p[3] << 24);
        }
        Digest abcd = h;
        for (int p = 0; p < 4; p++) {
            for (int q = 0; q < 16; q++) {
                int g = (M[p] * q + O[p]) % 16;
                std::uint32_t f = abcd[1] + rol(abcd[0] + mixFunction(p, abcd) + k[q + 16 * p] + w[g], rots[p][q % 4]);
                abcd[0] = abcd[3];
                abcd[3] = abcd[2];
                abcd[2] = abcd[1];
                abcd[1] = f;
            }
        }
        for (int p = 0; p < 4; p++) h[p] += abcd[p];
    }
    return h;
}

int main() {
    std::string msg = "Hello, World!";
    Digest d = md5(msg);
    std::printf("Original Text: %s\n", msg.c_str());
    std::printf("MD5 Hash:      ");
    for (int j = 0; j < 4; j++)
        for (int k = 0; k < 4; k++) std::printf("%02x", (d[j] >> (8 * k)) & 0xff);
    std::printf("\n");
    return 0;
}
