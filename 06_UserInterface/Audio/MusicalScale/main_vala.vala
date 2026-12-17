// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The Vala build links no libm, so sin and 2^(n/12) are computed in the program (a Taylor series and a product of the twelfth root of 2).
const int FS = 44100;
const int NOTE_SAMPLES = 22050; // 500 ms
const int FADE_LEN = 2205; // 50 ms

double my_sin (double x) {
    double two_pi = 2 * 3.14159265358979323846;
    x = x - two_pi * (double) (int64) (x / two_pi + 0.5);   // now in [-pi, pi]
    double term = x, sum = x;
    for (int n = 1; n < 20; n++) {
        term *= -x * x / ((2 * n) * (2 * n + 1));
        sum += term;
    }
    return sum;
}

double semitone_ratio (int n) {   // 2^(n/12) as a product of the twelfth root of 2
    double root = 1.0594630943592953, r = 1.0;
    for (int i = 0; i < n.abs (); i++) r *= root;
    return n < 0 ? 1.0 / r : r;
}

void put16 (uint8[] b, int at, uint v) {
    b[at] = (uint8) (v & 255);
    b[at + 1] = (uint8) ((v >> 8) & 255);
}

void put32 (uint8[] b, int at, uint v) {
    put16 (b, at, v & 65535);
    put16 (b, at + 2, (v >> 16) & 65535);
}

void put_tag (uint8[] b, int at, string t) {
    for (int i = 0; i < 4; i++) b[at + i] = (uint8) t[i];
}

void main () {
    string[] names = { "C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5" };
    int[] semitones = { 0, 2, 4, 5, 7, 9, 11, 12 };
    int total = names.length * NOTE_SAMPLES;
    uint data_len = (uint) total * 2;
    uint8[] wav = new uint8[44 + data_len];

    put_tag (wav, 0, "RIFF"); put32 (wav, 4, 36 + data_len);
    put_tag (wav, 8, "WAVE"); put_tag (wav, 12, "fmt "); put32 (wav, 16, 16);
    put16 (wav, 20, 1); put16 (wav, 22, 1); // PCM, mono
    put32 (wav, 24, FS); put32 (wav, 28, FS * 2);
    put16 (wav, 32, 2); put16 (wav, 34, 16);
    put_tag (wav, 36, "data"); put32 (wav, 40, data_len);

    for (int k = 0; k < names.length; k++) {
        double freq = 440.0 * semitone_ratio (semitones[k] - 9);
        print ("%s %.2f\n", names[k], freq);
        for (int i = 0; i < NOTE_SAMPLES; i++) {
            double s = my_sin (freq * ((double) i / FS) * 2 * 3.14159265358979323846);
            if (i >= NOTE_SAMPLES - FADE_LEN) s *= 1.0 - (double) (i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1);
            int16 v = (int16) (s * 32767);
            put16 (wav, 44 + (k * NOTE_SAMPLES + i) * 2, (uint) ((uint16) v));
        }
    }

    string? dir = Environment.get_variable ("EXAMPLE_BUILD_DIR");
    if (dir != null && dir != "") {
        try {
            FileUtils.set_data (dir + "/scale.wav", wav);
        } catch (FileError e) {
            stderr.printf ("%s\n", e.message);
        }
    }
    print ("Samples: %d\n", total);
    print ("WAV bytes: %d\n", wav.length);
}
