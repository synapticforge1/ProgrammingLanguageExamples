// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_py.py (the Rosetta Code C solution is a bit-packing file coder that needs GCC nested functions and unixdict.txt, so it cannot print the codes). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

#define MAX_CODES 4096
#define MAX_LEN 64

static char dict[MAX_CODES][MAX_LEN];

/* Index of s in dict[0..size), or -1. */
static int lookup(const char *s, int size) {
    for (int i = 0; i < size; i++)
        if (strcmp(dict[i], s) == 0) return i;
    return -1;
}

/* Compress a string to a list of output symbols; returns the count. */
static int compress(const char *uncompressed, int *result) {
    int dict_size = 256;
    for (int i = 1; i < 256; i++) { dict[i][0] = (char)i; dict[i][1] = 0; }
    dict[0][0] = 0; /* code 0 is the NUL byte; never used by this text */

    char w[MAX_LEN] = "";
    int n = 0;
    for (const char *p = uncompressed; *p; p++) {
        char wc[MAX_LEN];
        size_t len = strlen(w);
        memcpy(wc, w, len);
        wc[len] = *p;
        wc[len + 1] = 0;
        if (lookup(wc, dict_size) >= 0) {
            strcpy(w, wc);
        } else {
            result[n++] = lookup(w, dict_size);
            /* Add wc to the dictionary. */
            strcpy(dict[dict_size++], wc);
            w[0] = *p;
            w[1] = 0;
        }
    }
    /* Output the code for w. */
    if (w[0]) result[n++] = lookup(w, dict_size);
    return n;
}

/* Decompress a list of symbols to a string. */
static void decompress(const int *compressed, int count, char *out) {
    int dict_size = 256;
    for (int i = 1; i < 256; i++) { dict[i][0] = (char)i; dict[i][1] = 0; }

    char w[MAX_LEN];
    w[0] = (char)compressed[0];
    w[1] = 0;
    strcpy(out, w);
    for (int i = 1; i < count; i++) {
        int k = compressed[i];
        char entry[MAX_LEN];
        if (k < dict_size) {
            strcpy(entry, dict[k]);
        } else if (k == dict_size) {
            size_t len = strlen(w);
            memcpy(entry, w, len);
            entry[len] = w[0];
            entry[len + 1] = 0;
        } else {
            fprintf(stderr, "Bad compressed k: %d\n", k);
            return;
        }
        strcat(out, entry);

        /* Add w+entry[0] to the dictionary. */
        size_t len = strlen(w);
        memcpy(dict[dict_size], w, len);
        dict[dict_size][len] = entry[0];
        dict[dict_size][len + 1] = 0;
        dict_size++;

        strcpy(w, entry);
    }
}

int main(void) {
    int compressed[256];
    char decompressed[256];
    int n = compress("TOBEORNOTTOBEORTOBEORNOT", compressed);
    putchar('[');
    for (int i = 0; i < n; i++) printf(i ? ", %d" : "%d", compressed[i]);
    puts("]");
    decompress(compressed, n, decompressed);
    puts(decompressed);
    return 0;
}
