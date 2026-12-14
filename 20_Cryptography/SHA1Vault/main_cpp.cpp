// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_c.c. C++ has no standard SHA-1, so it is written by hand (one block per message).
#include <array>
#include <cstdint>
#include <print>
#include <string>
#include <vector>

static uint32_t rol(uint32_t x, int n) { return (x << n) | (x >> (32 - n)); }

// SHA-1 of a message shorter than 56 bytes (a single 64-byte block).
static std::array<uint8_t, 20> sha1(const std::string &msg) {
    std::array<uint8_t, 64> block{};
    for (size_t i = 0; i < msg.size(); i++) block[i] = (uint8_t)msg[i];
    block[msg.size()] = 0x80;
    uint64_t bits = (uint64_t)msg.size() * 8;
    for (int i = 0; i < 8; i++) block[63 - i] = (uint8_t)(bits >> (8 * i));
    uint32_t w[80];
    for (int i = 0; i < 16; i++)
        w[i] = ((uint32_t)block[4 * i] << 24) | ((uint32_t)block[4 * i + 1] << 16) | ((uint32_t)block[4 * i + 2] << 8) | block[4 * i + 3];
    for (int i = 16; i < 80; i++) w[i] = rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
    uint32_t h[5] = {0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0};
    uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4];
    for (int i = 0; i < 80; i++) {
        uint32_t f, k;
        if (i < 20) { f = (b & c) | (~b & d); k = 0x5A827999; }
        else if (i < 40) { f = b ^ c ^ d; k = 0x6ED9EBA1; }
        else if (i < 60) { f = (b & c) | (b & d) | (c & d); k = 0x8F1BBCDC; }
        else { f = b ^ c ^ d; k = 0xCA62C1D6; }
        uint32_t t = rol(a, 5) + f + e + k + w[i];
        e = d; d = c; c = rol(b, 30); b = a; a = t;
    }
    h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e;
    std::array<uint8_t, 20> out;
    for (int i = 0; i < 20; i++) out[i] = (uint8_t)(h[i / 4] >> (24 - 8 * (i % 4)));
    return out;
}

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
static std::vector<uint8_t> sha1_xor(const std::vector<uint8_t> &data, const std::string &key) {
    auto mask = sha1(key);
    std::vector<uint8_t> out(data.size());
    for (size_t i = 0; i < data.size(); i++) out[i] = data[i] ^ mask[i % 20];
    return out;
}

int main() {
    std::string text = "Default Secret Message";
    std::string key = "standard-key";
    std::vector<uint8_t> data(text.begin(), text.end());
    auto enc = sha1_xor(data, key);
    auto dec = sha1_xor(enc, key);
    std::string hex;
    for (uint8_t b : enc) hex += std::format("{:02x}", b);
    std::println("Message:   {}", text);
    std::println("Encrypted: {}", hex);
    std::println("Decrypted: {}", std::string(dec.begin(), dec.end()));
}
