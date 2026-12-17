// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (the Rosetta Code C solution plays the notes through the sound device; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define FS 44100
#define NOTE_SAMPLES 22050 /* 500 ms */
#define FADE_LEN 2205      /* 50 ms */
#define NOTES 8

static void put16(unsigned char *p, unsigned v) { p[0] = v & 255; p[1] = (v >> 8) & 255; }
static void put32(unsigned char *p, unsigned long v) { put16(p, v & 65535); put16(p + 2, (v >> 16) & 65535); }

int main(void) {
    const char *names[NOTES] = {"C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"};
    const int semitones[NOTES] = {0, 2, 4, 5, 7, 9, 11, 12};
    double freqs[NOTES];
    static int16_t pcm[NOTES * NOTE_SAMPLES];
    const double PI = 3.14159265358979323846;

    for (int k = 0; k < NOTES; k++) {
        freqs[k] = 440.0 * pow(2.0, (semitones[k] - 9) / 12.0);
        printf("%s %.2f\n", names[k], freqs[k]);
        for (int i = 0; i < NOTE_SAMPLES; i++) {
            double s = sin(freqs[k] * ((double)i / FS) * 2 * PI);
            if (i >= NOTE_SAMPLES - FADE_LEN) s *= 1.0 - (double)(i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1);
            pcm[k * NOTE_SAMPLES + i] = (int16_t)(s * 32767);
        }
    }
    unsigned long data_len = (unsigned long)sizeof pcm;

    const char *dir = getenv("EXAMPLE_BUILD_DIR");
    if (dir && *dir) {
        char path[1024];
        snprintf(path, sizeof path, "%s/scale.wav", dir);
        unsigned char h[44];
        memcpy(h, "RIFF", 4); put32(h + 4, 36 + data_len);
        memcpy(h + 8, "WAVEfmt ", 8); put32(h + 16, 16);
        put16(h + 20, 1); put16(h + 22, 1);          /* PCM, mono */
        put32(h + 24, FS); put32(h + 28, FS * 2);    /* rate, byte rate */
        put16(h + 32, 2); put16(h + 34, 16);         /* block align, bits */
        memcpy(h + 36, "data", 4); put32(h + 40, data_len);
        FILE *f = fopen(path, "wb");
        if (!f) { perror(path); return 1; }
        fwrite(h, 1, 44, f);
        for (int i = 0; i < NOTES * NOTE_SAMPLES; i++) {
            unsigned char b[2];
            put16(b, (uint16_t)pcm[i]);
            fwrite(b, 1, 2, f);
        }
        fclose(f);
    }
    printf("Samples: %d\n", NOTES * NOTE_SAMPLES);
    printf("WAV bytes: %lu\n", 44 + data_len);
    return 0;
}
