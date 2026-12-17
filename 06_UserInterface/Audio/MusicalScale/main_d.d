// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.file : write;
import std.math : PI, pow, sin;
import std.process : environment;
import std.stdio : writefln;

enum FS = 44100;
enum NOTE_SAMPLES = 22050; // 500 ms
enum FADE_LEN = 2205; // 50 ms

void put16(ubyte[] b, size_t at, uint v)
{
    b[at] = cast(ubyte)(v & 255);
    b[at + 1] = cast(ubyte)((v >> 8) & 255);
}

void put32(ubyte[] b, size_t at, uint v)
{
    put16(b, at, v & 65535);
    put16(b, at + 2, (v >> 16) & 65535);
}

void main()
{
    string[8] names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"];
    int[8] semitones = [0, 2, 4, 5, 7, 9, 11, 12];
    enum total = 8 * NOTE_SAMPLES;
    uint dataLen = total * 2;
    auto wav = new ubyte[44 + dataLen];

    wav[0 .. 4] = cast(ubyte[]) "RIFF"; put32(wav, 4, 36 + dataLen);
    wav[8 .. 16] = cast(ubyte[]) "WAVEfmt "; put32(wav, 16, 16);
    put16(wav, 20, 1); put16(wav, 22, 1); // PCM, mono
    put32(wav, 24, FS); put32(wav, 28, FS * 2);
    put16(wav, 32, 2); put16(wav, 34, 16);
    wav[36 .. 40] = cast(ubyte[]) "data"; put32(wav, 40, dataLen);

    foreach (k; 0 .. 8)
    {
        double freq = 440.0 * pow(2.0, (semitones[k] - 9) / 12.0);
        writefln("%s %.2f", names[k], freq);
        foreach (i; 0 .. NOTE_SAMPLES)
        {
            double s = sin(freq * (cast(double) i / FS) * 2 * PI);
            if (i >= NOTE_SAMPLES - FADE_LEN)
                s *= 1.0 - cast(double)(i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1);
            short v = cast(short)(s * 32767);
            put16(wav, 44 + (k * NOTE_SAMPLES + i) * 2, cast(ushort) v);
        }
    }

    string dir = environment.get("EXAMPLE_BUILD_DIR", "");
    if (dir.length > 0)
        write(dir ~ "/scale.wav", wav);
    writefln("Samples: %d", total);
    writefln("WAV bytes: %d", wav.length);
}
