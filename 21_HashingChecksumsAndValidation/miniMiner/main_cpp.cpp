// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py. C++ has no standard SHA-256, so it is written by hand (one block per message).
#include <array>
#include <bit>
#include <cstdint>
#include <iostream>
#include <optional>
#include <string>

static constexpr std::array<uint32_t, 64> K = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
};

using Digest = std::array<uint8_t, 32>;

// SHA-256 of a message of at most 55 bytes (a single 64-byte block).
static Digest sha256(const uint8_t *msg, size_t len) {
    std::array<uint8_t, 64> blk{};
    std::array<uint32_t, 64> w{};
    std::array<uint32_t, 8> h = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
    for (size_t i = 0; i < len; i++) blk[i] = msg[i];
    blk[len] = 0x80;
    uint64_t bits = static_cast<uint64_t>(len) * 8;
    for (int i = 0; i < 8; i++) blk[63 - i] = static_cast<uint8_t>(bits >> (8 * i));

    for (int i = 0; i < 16; i++)
        w[i] = (uint32_t(blk[4 * i]) << 24) | (uint32_t(blk[4 * i + 1]) << 16) | (uint32_t(blk[4 * i + 2]) << 8) | blk[4 * i + 3];
    for (int i = 16; i < 64; i++) {
        uint32_t s0 = std::rotr(w[i - 15], 7) ^ std::rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
        uint32_t s1 = std::rotr(w[i - 2], 17) ^ std::rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = w[i - 16] + s0 + w[i - 7] + s1;
    }
    uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
    for (int i = 0; i < 64; i++) {
        uint32_t S1 = std::rotr(e, 6) ^ std::rotr(e, 11) ^ std::rotr(e, 25);
        uint32_t ch = (e & f) ^ (~e & g);
        uint32_t t1 = hh + S1 + ch + K[i] + w[i];
        uint32_t S0 = std::rotr(a, 2) ^ std::rotr(a, 13) ^ std::rotr(a, 22);
        uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
        uint32_t t2 = S0 + maj;
        hh = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
    }
    h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    Digest out{};
    for (int i = 0; i < 8; i++) {
        out[4 * i] = static_cast<uint8_t>(h[i] >> 24);
        out[4 * i + 1] = static_cast<uint8_t>(h[i] >> 16);
        out[4 * i + 2] = static_cast<uint8_t>(h[i] >> 8);
        out[4 * i + 3] = static_cast<uint8_t>(h[i]);
    }
    return out;
}

static std::string to_hex(const Digest &d) {
    static const char *digits = "0123456789abcdef";
    std::string s;
    for (uint8_t b : d) {
        s += digits[b >> 4];
        s += digits[b & 15];
    }
    return s;
}

static std::optional<long long> mine(const std::string &text, const std::string &difficulty, long long start_nonce, long long step_by, long long limit) {
    long long nonce = start_nonce;
    while (nonce < limit) {
        // Create the input string: "Rosetta code" + nonce
        std::string input = text + std::to_string(nonce);

        // Double SHA-256: the second hash is of the raw bytes of the first
        Digest first_pass = sha256(reinterpret_cast<const uint8_t *>(input.data()), input.size());
        std::string final_hash = to_hex(sha256(first_pass.data(), first_pass.size()));

        if (final_hash.starts_with(difficulty)) return nonce;

        nonce += step_by;
    }
    return std::nullopt;
}

int main() {
    std::string text = "Rosetta code";
    std::string difficulty = "000000";
    long long range_limit = 13000000;

    // PASS 1: EVEN
    std::cout << "Starting PASS 1: Even numbers only...\n";
    if (auto r = mine(text, difficulty, 0, 2, range_limit)) {
        std::cout << "Success! Found in Even Pass. Nonce: " << *r << "\n";
        return 0;
    }

    // PASS 2: ODD
    std::cout << "Even Pass failed. Starting PASS 2: Odd numbers only...\n";
    if (auto r = mine(text, difficulty, 1, 2, range_limit)) {
        std::cout << "Success! Found in Odd Pass. Nonce: " << *r << "\n";
        return 0;
    }

    std::cout << "No hash found within the range 0-" << range_limit << "\n";
    return 0;
}
