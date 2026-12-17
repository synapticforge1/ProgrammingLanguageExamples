// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (the Rosetta Code C++ solution plays the notes through a MIDI device; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <print>
#include <string>
#include <vector>

constexpr int FS = 44100;
constexpr int NOTE_SAMPLES = 22050; // 500 ms
constexpr int FADE_LEN = 2205;      // 50 ms

static void put16(std::string& s, unsigned v) { s += char(v & 255); s += char((v >> 8) & 255); }
static void put32(std::string& s, unsigned long v) { put16(s, v & 65535); put16(s, (v >> 16) & 65535); }

int main() {
    const std::vector<std::string> names = {"C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"};
    const int semitones[] = {0, 2, 4, 5, 7, 9, 11, 12};
    std::vector<int16_t> pcm;
    const double PI = 3.14159265358979323846;

    for (size_t k = 0; k < names.size(); k++) {
        double freq = 440.0 * std::pow(2.0, (semitones[k] - 9) / 12.0);
        std::println("{} {:.2f}", names[k], freq);
        for (int i = 0; i < NOTE_SAMPLES; i++) {
            double s = std::sin(freq * (double(i) / FS) * 2 * PI);
            if (i >= NOTE_SAMPLES - FADE_LEN) s *= 1.0 - double(i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1);
            pcm.push_back(int16_t(s * 32767));
        }
    }
    unsigned long dataLen = pcm.size() * 2;

    const char* dir = std::getenv("EXAMPLE_BUILD_DIR");
    if (dir && *dir) {
        std::string h = "RIFF";
        put32(h, 36 + dataLen);
        h += "WAVEfmt ";
        put32(h, 16);
        put16(h, 1); put16(h, 1);       // PCM, mono
        put32(h, FS); put32(h, FS * 2); // rate, byte rate
        put16(h, 2); put16(h, 16);      // block align, bits
        h += "data";
        put32(h, dataLen);
        for (int16_t v : pcm) put16(h, uint16_t(v));
        std::ofstream f(std::string(dir) + "/scale.wav", std::ios::binary);
        f.write(h.data(), h.size());
    }
    std::println("Samples: {}", pcm.size());
    std::println("WAV bytes: {}", 44 + dataLen);
}
