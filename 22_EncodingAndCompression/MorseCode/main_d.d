// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the current compiler (shared static this) and the shared test data: it keeps the immutable morsecode associative array and the loop over the characters, but writes morse.wav (D32). See ATTRIBUTION.md.
import std.ascii : toUpper;
import std.file : write;
import std.stdio;
import std.string : strip;
import std.array : split;

immutable string[char] morsecode;

enum eMs = 50;      // element time in ms
enum freq = 1280;   // tone frequency in Hz
enum rate = 44100;

shared static this() {
    morsecode = [
        '!': "---.", '"': ".-..-.", '$': "...-..-", '\'': ".----.", '(': "-.--.", ')': "-.--.-",
        '+': ".-.-.", ',': "--..--", '-': "-....-", '.': ".-.-.-", '/': "-..-.",
        '0': "-----", '1': ".----", '2': "..---", '3': "...--", '4': "....-",
        '5': ".....", '6': "-....", '7': "--...", '8': "---..", '9': "----.",
        ':': "---...", ';': "-.-.-.", '=': "-...-", '?': "..--..", '@': ".--.-.",
        'A': ".-", 'B': "-...", 'C': "-.-.", 'D': "-..", 'E': ".", 'F': "..-.",
        'G': "--.", 'H': "....", 'I': "..", 'J': ".---", 'K': "-.-", 'L': ".-..",
        'M': "--", 'N': "-.", 'O': "---", 'P': ".--.", 'Q': "--.-", 'R': ".-.",
        'S': "...", 'T': "-", 'U': "..-", 'V': "...-", 'W': ".--", 'X': "-..-",
        'Y': "-.--", 'Z': "--..",
        '[': "-.--.", ']': "-.--.-", '_': "..--.-"
    ];
}

short[] audio;

// Integer-only samples (a triangle wave) so every language writes the same bytes.
void segment(int frequency, int durationMs) {
    int count = rate * durationMs / 1000;
    foreach (i; 0 .. count) {
        int s = 0;
        if (frequency != 0) {
            int p = i * frequency % rate;
            s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - rate);
        }
        audio ~= cast(short) s;
    }
}

void put(ref ubyte[] wav, uint v, int bytes) {
    foreach (i; 0 .. bytes)
        wav ~= cast(ubyte)((v >> (8 * i)) & 255);
}

void main() {
    string message = "The red fox chased the black sheep.";
    writeln("Message: ", message);
    string shown;
    foreach (word; strip(message).split(' ')) {
        foreach (ch; word) {
            char c = cast(char) toUpper(ch);
            string code = (c in morsecode) ? morsecode[c] : "?";
            shown ~= code ~ " ";
            foreach (element; code) {
                segment(freq, element == '-' ? 3 * eMs : eMs);
                segment(0, eMs);              // gap inside a letter (1E)
            }
            segment(0, 2 * eMs);              // gap between letters (3E in all)
        }
        segment(0, 4 * eMs);                  // gap between words (7E in all)
        shown ~= "   ";
    }
    writeln(shown);

    // RIFF/WAVE, PCM, 16-bit mono
    uint data = cast(uint)(audio.length * 2);
    ubyte[] wav = cast(ubyte[]) "RIFF".dup;
    put(wav, 36 + data, 4);
    wav ~= cast(ubyte[]) "WAVEfmt ".dup;
    put(wav, 16, 4); put(wav, 1, 2); put(wav, 1, 2); put(wav, rate, 4); put(wav, rate * 2, 4); put(wav, 2, 2); put(wav, 16, 2);
    wav ~= cast(ubyte[]) "data".dup;
    put(wav, data, 4);
    foreach (s; audio)
        put(wav, cast(ushort) s, 2);
    uint sum = 0;
    foreach (b; wav)
        sum += b;
    write("morse.wav", wav);
    writefln("Wrote morse.wav: %d bytes, checksum %d", wav.length, sum);
}
