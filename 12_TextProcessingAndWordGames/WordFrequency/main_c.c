// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the zig toolchain (no glib: plain C hash table, UTF-8 decoding by hand). See ATTRIBUTION.md.
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct word_count_tag {
    const char* word;
    size_t count;
    size_t first; // index of first occurrence: breaks ties, like Python's Counter
} word_count;

int compare_word_count(const void* p1, const void* p2) {
    const word_count* w1 = p1;
    const word_count* w2 = p2;
    if (w1->count > w2->count)
        return -1;
    if (w1->count < w2->count)
        return 1;
    if (w1->first < w2->first)
        return -1;
    return w1->first > w2->first;
}

// Decode one UTF-8 code point at text[*i], advancing *i.
static unsigned next_cp(const unsigned char* t, size_t n, size_t* i) {
    unsigned c = t[(*i)++];
    int extra = c >= 0xF0 ? 3 : c >= 0xE0 ? 2 : c >= 0xC0 ? 1 : 0;
    if (extra) {
        c &= 0x3F >> extra;
        while (extra-- && *i < n)
            c = (c << 6) | (t[(*i)++] & 0x3F);
    }
    return c;
}

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
static bool is_word(unsigned c) {
    if (c < 0x80)
        return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
    if (c == 0xAA || c == 0xB5 || c == 0xBA || c == 0xB2 || c == 0xB3 || c == 0xB9 || (c >= 0xBC && c <= 0xBE))
        return true;
    return (c >= 0xC0 && c <= 0xFF && c != 0xD7 && c != 0xF7) || (c >= 0x100 && c <= 0x17F);
}

static unsigned to_lower(unsigned c) {
    if (c >= 'A' && c <= 'Z')
        return c + 32;
    if ((c >= 0xC0 && c <= 0xDE && c != 0xD7) || c == 0x152)
        return c == 0x152 ? 0x153 : c + 32;
    return c;
}

static size_t put_utf8(char* out, unsigned c) {
    if (c < 0x80) { out[0] = (char)c; return 1; }
    if (c < 0x800) { out[0] = (char)(0xC0 | (c >> 6)); out[1] = (char)(0x80 | (c & 0x3F)); return 2; }
    out[0] = (char)(0xE0 | (c >> 12)); out[1] = (char)(0x80 | ((c >> 6) & 0x3F)); out[2] = (char)(0x80 | (c & 0x3F));
    return 3;
}

#define TABLE_SIZE (1u << 17)

static word_count* words;
static size_t size;
static int table[TABLE_SIZE]; // index + 1 into words, 0 = empty

static void add_word(const char* w, size_t len) {
    unsigned h = 2166136261u;
    for (size_t i = 0; i < len; i++)
        h = (h ^ (unsigned char)w[i]) * 16777619u;
    unsigned slot = h & (TABLE_SIZE - 1);
    while (table[slot]) {
        word_count* e = &words[table[slot] - 1];
        if (strlen(e->word) == len && memcmp(e->word, w, len) == 0) {
            e->count++;
            return;
        }
        slot = (slot + 1) & (TABLE_SIZE - 1);
    }
    char* copy = malloc(len + 1);
    memcpy(copy, w, len);
    copy[len] = 0;
    words[size].word = copy;
    words[size].count = 1;
    words[size].first = size;
    table[slot] = (int)++size;
}

bool get_top_words(const char* filename, size_t count) {
    FILE* f = fopen(filename, "rb");
    if (f == NULL) {
        fprintf(stderr, "cannot open %s\n", filename);
        return false;
    }
    fseek(f, 0, SEEK_END);
    long file_size = ftell(f);
    fseek(f, 0, SEEK_SET);
    unsigned char* text = malloc((size_t)file_size + 1);
    size_t n = fread(text, 1, (size_t)file_size, f);
    fclose(f);
    words = malloc(sizeof(word_count) * (TABLE_SIZE / 2));

    char* word = malloc(n + 1);
    size_t len = 0, i = 0;
    while (i < n) {
        unsigned c = next_cp(text, n, &i);
        if (is_word(c)) {
            len += put_utf8(word + len, to_lower(c));
        } else if (len > 0) {
            add_word(word, len);
            len = 0;
        }
    }
    if (len > 0)
        add_word(word, len);

    // Sort words in decreasing order of frequency
    qsort(words, size, sizeof(word_count), compare_word_count);

    // Print the most common words
    if (count > size)
        count = size;
    printf("%10s %6s\n", "WORD", "COUNT");
    for (size_t k = 0; k < count; ++k)
        printf("%10s %6zu\n", words[k].word, words[k].count);
    return true;
}

int main(void) {
    if (!get_top_words("rsc/les_mis_135-0.txt", 10))
        return EXIT_FAILURE;
    return EXIT_SUCCESS;
}
