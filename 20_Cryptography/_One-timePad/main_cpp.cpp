// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cctype>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

namespace fs = std::filesystem;

const std::string PAD = "rsc/pad.1tp";        // the task's Wikipedia example pad (never changed)
const std::string COPY = "otp_demo.1tp";  // temporary working copy, deleted at the end
const std::string MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
std::string letters(const std::string& s) {
    std::string out;
    for (unsigned char c : s)
        if (std::isalpha(c)) out += (char)std::toupper(c);
    return out;
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
std::string shift(const std::string& text, const std::string& key, int sign) {
    std::string out;
    for (size_t i = 0; i < text.size(); i++)
        out += (char)((text[i] - 'A' + sign * (key[i] - 'A') + 26) % 26 + 'A');
    return out;
}

std::vector<std::string> read_lines(const std::string& name) {
    std::ifstream in(name);
    std::vector<std::string> lines;
    std::string line;
    while (std::getline(in, line)) lines.push_back(line);
    return lines;
}

void write_lines(const std::string& name, const std::vector<std::string>& lines) {
    std::ofstream out(name, std::ios::binary);
    for (const auto& l : lines) out << l << "\n";
}

// Use the next unused pad line: return its index and mark it used with '-'.
size_t use_key(std::vector<std::string>& lines) {
    for (size_t i = 0; i < lines.size(); i++)
        if (!lines[i].empty() && lines[i][0] == ' ') {
            lines[i][0] = '-';
            return i;
        }
    throw std::runtime_error("pad is all used up");
}

int main() {
    fs::copy_file(PAD, COPY, fs::copy_options::overwrite_existing);
    auto lines = read_lines(COPY);
    int used = 0;
    for (const auto& l : lines) used += !l.empty() && l[0] == '-';
    std::cout << "Pad copy " << COPY << ": " << lines.size() << " lines, " << used << " used\n";

    std::string plain = letters(MESSAGE);
    std::cout << "Message    : " << MESSAGE << "\n";
    std::cout << "Plaintext  : " << plain << "\n";

    size_t idx = use_key(lines);
    std::string key = letters(lines[idx]).substr(0, plain.size());
    std::cout << "Pad line   : " << idx + 1 << "\n";
    std::cout << "Key letters: " << key << "\n";
    std::string cipher = shift(plain, key, 1);
    std::cout << "Ciphertext : " << cipher << "\n";
    write_lines(COPY, lines);

    std::cout << "Pad copy after encryption:\n";
    for (auto line : read_lines(COPY)) {
        while (!line.empty() && line.back() == ' ') line.pop_back();
        std::cout << line << "\n";
    }

    // The receiver's side: the same pad line, now marked used, decrypts the message.
    lines = read_lines(COPY);
    key = letters(lines[idx]).substr(0, cipher.size());
    std::cout << "Decrypted  : " << shift(cipher, key, -1) << "\n";

    fs::remove(COPY);
    std::cout << "Pad copy deleted.\n";
    return 0;
}
