// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC version needs OpenSSL; this one uses a hand-written SHA-256 (one block) and keeps std::async.
#include <array>
#include <cstdint>
#include <cstdio>
#include <future>
#include <string>
#include <vector>

static const uint32_t K[64] = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
};

using Digest = std::array<uint32_t, 8>;

static inline uint32_t ror(uint32_t x, int n) { return (x >> n) | (x << (32 - n)); }

// SHA-256 of a 5-byte message: the padded message is a single 64-byte block.
static Digest sha256_5(const char *msg) {
    uint32_t w[64] = {0};
    w[0] = (uint32_t)(uint8_t)msg[0] << 24 | (uint32_t)(uint8_t)msg[1] << 16 |
           (uint32_t)(uint8_t)msg[2] << 8 | (uint8_t)msg[3];
    w[1] = (uint32_t)(uint8_t)msg[4] << 24 | 0x80u << 16;
    w[15] = 40;  // message length in bits
    for (int i = 16; i < 64; i++) {
        uint32_t s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3);
        uint32_t s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = w[i - 16] + s0 + w[i - 7] + s1;
    }
    uint32_t a = 0x6a09e667, b = 0xbb67ae85, c = 0x3c6ef372, d = 0xa54ff53a;
    uint32_t e = 0x510e527f, f = 0x9b05688c, g = 0x1f83d9ab, h = 0x5be0cd19;
    for (int i = 0; i < 64; i++) {
        uint32_t t1 = h + (ror(e, 6) ^ ror(e, 11) ^ ror(e, 25)) + ((e & f) ^ (~e & g)) + K[i] + w[i];
        uint32_t t2 = (ror(a, 2) ^ ror(a, 13) ^ ror(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
        h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
    }
    return {a + 0x6a09e667, b + 0xbb67ae85, c + 0x3c6ef372, d + 0xa54ff53a,
            e + 0x510e527f, f + 0x9b05688c, g + 0x1f83d9ab, h + 0x5be0cd19};
}

static bool parse(const std::string &hash, Digest &out) {
    if (hash.length() != 64) return false;
    for (int i = 0; i < 8; ++i) {
        unsigned int x;
        if (sscanf(&hash[i * 8], "%8x", &x) != 1) return false;
        out[i] = x;
    }
    return true;
}

class password_finder {
    std::vector<std::string> hashes;
    std::vector<Digest> digests;
    std::vector<std::string> found;  // found[m] is the password for hash m; one writer per slot
    void find_passwords(char);
public:
    void find_passwords(const std::vector<std::string>&);
};

void password_finder::find_passwords(char ch) {
    char passwd[6] = {ch, 'a', 'a', 'a', 'a', '\0'};
    for (;;) {
        Digest d = sha256_5(passwd);
        for (size_t m = 0; m < hashes.size(); ++m)
            if (d == digests[m]) found[m] = passwd;

        int i = 4;
        for (; i >= 1; --i) {
            if (passwd[i] < 'z') { ++passwd[i]; break; }
            passwd[i] = 'a';
        }
        if (i < 1) return;
    }
}

void password_finder::find_passwords(const std::vector<std::string>& h) {
    hashes = h;
    digests.resize(hashes.size());
    found.assign(hashes.size(), "");
    for (size_t i = 0; i < hashes.size(); ++i)
        if (!parse(hashes[i], digests[i])) return;
    std::vector<std::future<void>> futures;
    for (char c = 'a'; c <= 'z'; ++c)
        futures.push_back(std::async(std::launch::async, [this, c]() { find_passwords(c); }));
    for (auto &f : futures) f.get();
    // Print in the task's hash order, not in the order the tasks finish.
    for (size_t m = 0; m < hashes.size(); ++m)
        if (!found[m].empty()) printf("%s => %s\n", found[m].c_str(), hashes[m].c_str());
}

int main() {
    password_finder().find_passwords({
        "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
        "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
        "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f"});
}
