// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data: it keeps the character table and the loop over the input, but writes morse.wav (D32) instead of calling the Windows Beep. See ATTRIBUTION.md.
#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
using namespace std;

const int E_MS = 50;     // element time in ms
const int FREQ = 1280;   // tone frequency in Hz
const int RATE = 44100;

const string ascii = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
const vector<string> morse = {
    "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
    "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
    "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
    ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
    "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
    "-.--.", "-.--.-", "..--.-"};

vector<int16_t> audio;

// Integer-only samples (a triangle wave) so every language writes the same bytes.
void segment(int freq, int duration_ms) {
    int count = RATE * duration_ms / 1000;
    for (int i = 0; i < count; i++) {
        int s = 0;
        if (freq != 0) {
            int p = i * freq % RATE;
            int q = p < 11025 ? p : p < 33075 ? 22050 - p : p - RATE;
            s = 2 * q;
        }
        audio.push_back((int16_t)s);
    }
}

void put(vector<unsigned char>& b, uint32_t v, int bytes) {
    for (int i = 0; i < bytes; i++) b.push_back((v >> (8 * i)) & 255);
}

int main() {
    string message = "The red fox chased the black sheep.";
    cout << "Message: " << message << "\n";
    for (size_t i = 0; i <= message.size(); i++) {
        char c = i < message.size() ? (char)toupper((unsigned char)message[i]) : ' ';
        if (c == ' ') {                       // end of a word: 7E gap in all (3E + 4E)
            segment(0, 4 * E_MS);
            cout << "   ";
            continue;
        }
        size_t x = ascii.find(c);
        string code = x == string::npos ? "?" : morse[x];
        cout << code << " ";
        for (char m : code) {
            segment(FREQ, m == '-' ? 3 * E_MS : E_MS);
            segment(0, E_MS);                 // gap inside a letter (1E)
        }
        segment(0, 2 * E_MS);                 // gap between letters (3E in all)
    }
    cout << "\n";

    // RIFF/WAVE, PCM, 16-bit mono
    vector<unsigned char> wav;
    uint32_t data = (uint32_t)audio.size() * 2;
    for (char ch : string("RIFF")) wav.push_back(ch);
    put(wav, 36 + data, 4);
    for (char ch : string("WAVEfmt ")) wav.push_back(ch);
    put(wav, 16, 4); put(wav, 1, 2); put(wav, 1, 2); put(wav, RATE, 4); put(wav, RATE * 2, 4); put(wav, 2, 2); put(wav, 16, 2);
    for (char ch : string("data")) wav.push_back(ch);
    put(wav, data, 4);
    for (int16_t s : audio) put(wav, (uint16_t)s, 2);
    uint32_t sum = 0;
    for (unsigned char b : wav) sum += b;
    ofstream("morse.wav", ios::binary).write((const char*)wav.data(), wav.size());
    cout << "Wrote morse.wav: " << wav.size() << " bytes, checksum " << sum << "\n";
}
