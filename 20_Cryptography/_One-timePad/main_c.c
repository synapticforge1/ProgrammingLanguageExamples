// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PAD "rsc/pad.1tp"          /* the task's Wikipedia example pad (never changed) */
#define COPY "otp_demo.1tp"    /* temporary working copy, deleted at the end */
#define MESSAGE "SEND MORE MONEY TO THE OLD MILL AT NOON"
#define MAXLINES 64
#define MAXLEN 256

static char lines[MAXLINES][MAXLEN];
static int nlines;

/* Keep only the letters A-Z (whitespace and the '-' used mark are ignored). */
static void letters(const char *s, char *out) {
    for (; *s; s++)
        if (isalpha((unsigned char)*s)) *out++ = (char)toupper((unsigned char)*s);
    *out = 0;
}

/* Vigenere-style letter addition: sign +1 encrypts, -1 decrypts. */
static void shift(const char *text, const char *key, int sign, char *out) {
    size_t n = strlen(text);
    for (size_t i = 0; i < n; i++)
        out[i] = (char)((text[i] - 'A' + sign * (key[i] - 'A') + 26) % 26 + 'A');
    out[n] = 0;
}

static void copy_file(const char *from, const char *to) {
    FILE *in = fopen(from, "rb"), *out = fopen(to, "wb");
    if (!in || !out) { fputs("cannot copy pad\n", stderr); exit(1); }
    int c;
    while ((c = fgetc(in)) != EOF) fputc(c, out);
    fclose(in);
    fclose(out);
}

static void read_lines(const char *name) {
    FILE *f = fopen(name, "rb");
    if (!f) { fputs("cannot read pad\n", stderr); exit(1); }
    nlines = 0;
    while (nlines < MAXLINES && fgets(lines[nlines], MAXLEN, f)) {
        lines[nlines][strcspn(lines[nlines], "\r\n")] = 0;
        nlines++;
    }
    fclose(f);
}

static void write_lines(const char *name) {
    FILE *f = fopen(name, "wb");
    if (!f) { fputs("cannot write pad\n", stderr); exit(1); }
    for (int i = 0; i < nlines; i++) fprintf(f, "%s\n", lines[i]);
    fclose(f);
}

/* Use the next unused pad line: return its index and mark it used with '-'. */
static int use_key(void) {
    for (int i = 0; i < nlines; i++)
        if (lines[i][0] == ' ') {
            lines[i][0] = '-';
            return i;
        }
    fputs("pad is all used up\n", stderr);
    exit(1);
}

int main(void) {
    char plain[MAXLEN], key[MAXLEN], all[MAXLEN], cipher[MAXLEN], dec[MAXLEN];
    copy_file(PAD, COPY);
    read_lines(COPY);
    int used = 0;
    for (int i = 0; i < nlines; i++) used += lines[i][0] == '-';
    printf("Pad copy %s: %d lines, %d used\n", COPY, nlines, used);

    letters(MESSAGE, plain);
    printf("Message    : %s\n", MESSAGE);
    printf("Plaintext  : %s\n", plain);

    int idx = use_key();
    letters(lines[idx], all);
    size_t n = strlen(plain);
    memcpy(key, all, n);
    key[n] = 0;
    printf("Pad line   : %d\n", idx + 1);
    printf("Key letters: %s\n", key);
    shift(plain, key, 1, cipher);
    printf("Ciphertext : %s\n", cipher);
    write_lines(COPY);

    puts("Pad copy after encryption:");
    read_lines(COPY);
    for (int i = 0; i < nlines; i++) {
        size_t len = strlen(lines[i]);
        while (len > 0 && lines[i][len - 1] == ' ') lines[i][--len] = 0;
        puts(lines[i]);
    }

    /* The receiver's side: the same pad line, now marked used, decrypts the message. */
    read_lines(COPY);
    letters(lines[idx], all);
    n = strlen(cipher);
    memcpy(key, all, n);
    key[n] = 0;
    shift(cipher, key, -1, dec);
    printf("Decrypted  : %s\n", dec);

    if (remove(COPY) != 0) { fputs("cannot delete copy\n", stderr); return 1; }
    puts("Pad copy deleted.");
    return 0;
}
