/* Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code */
/* Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (MorseCode_c.c), adapted to the shared test data: it keeps the ascii/code tables and the translate loop, but writes morse.wav (D32) instead of printing beep commands. See ATTRIBUTION.md. */
#include <ctype.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define E_MS 50      /* element time in ms */
#define FREQ 1280    /* tone frequency in Hz */
#define RATE 44100

static const char *ascii = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
static const char *itu[] = {
  "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
  "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
  "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
  ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
  "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
  "-.--.", "-.--.-", "..--.-"
};

static int16_t audio[800000];
static size_t n_audio = 0;

/* Integer-only samples (a triangle wave) so every language writes the same bytes. */
static void segment(int freq, int duration_ms) {
  int count = RATE * duration_ms / 1000;
  for (int i = 0; i < count; i++) {
    int s = 0;
    if (freq != 0) {
      int p = i * freq % RATE;
      int q = p < 11025 ? p : p < 33075 ? 22050 - p : p - RATE;
      s = 2 * q;
    }
    audio[n_audio++] = (int16_t)s;
  }
}

static void put16(unsigned char *b, unsigned v) { b[0] = v & 255; b[1] = (v >> 8) & 255; }
static void put32(unsigned char *b, uint32_t v) { put16(b, v & 65535); put16(b + 2, v >> 16); }

int main(void) {
  const char *message = "The red fox chased the black sheep.";
  printf("Message: %s\n", message);
  size_t len = strlen(message);
  for (size_t i = 0; i <= len; i++) {
    int c = toupper((unsigned char)message[i]);
    if (c == ' ' || c == '\0') {          /* end of a word: gap of 7E in all (3E + 4E) */
      segment(0, 4 * E_MS);
      printf("   ");
      continue;
    }
    const char *pc = strchr(ascii, c);
    const char *code = pc ? itu[pc - ascii] : "?";
    printf("%s ", code);
    for (const char *m = code; *m; m++) {
      segment(FREQ, *m == '-' ? 3 * E_MS : E_MS);
      segment(0, E_MS);                  /* gap inside a letter (1E) */
    }
    segment(0, 2 * E_MS);                /* gap between letters (3E in all) */
  }
  printf("\n");

  /* RIFF/WAVE, PCM, 16-bit mono */
  static unsigned char wav[44 + 1600000];
  uint32_t data = (uint32_t)(n_audio * 2);
  memcpy(wav, "RIFF", 4); put32(wav + 4, 36 + data); memcpy(wav + 8, "WAVE", 4);
  memcpy(wav + 12, "fmt ", 4); put32(wav + 16, 16); put16(wav + 20, 1); put16(wav + 22, 1);
  put32(wav + 24, RATE); put32(wav + 28, RATE * 2); put16(wav + 32, 2); put16(wav + 34, 16);
  memcpy(wav + 36, "data", 4); put32(wav + 40, data);
  for (size_t i = 0; i < n_audio; i++) put16(wav + 44 + 2 * i, (unsigned)(uint16_t)audio[i]);
  size_t total = 44 + data;
  uint32_t sum = 0;
  for (size_t i = 0; i < total; i++) sum += wav[i];
  FILE *f = fopen("morse.wav", "wb");
  if (!f || fwrite(wav, 1, total, f) != total) return 1;
  fclose(f);
  printf("Wrote morse.wav: %zu bytes, checksum %u\n", total, sum);
  return 0;
}
