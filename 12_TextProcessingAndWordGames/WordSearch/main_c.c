// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#define N_ROWS 10
#define N_COLS 10
#define GRID_SIZE (N_ROWS * N_COLS)
#define MIN_WORDS 25
#define MAX_SOL 128

static const int dirs[8][2] = {{1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1}};

typedef struct { char w[12]; } Word;

typedef struct {
    int num_attempts;
    char cells[N_ROWS][N_COLS];
    char solutions[MAX_SOL][40];
    int nsol;
} Grid;

/* Shared generator (same in every language of this example): 32-bit LCG, fixed seed. */
static uint32_t state = 12345;

static int rnd(int n) {
    state = state * 1664525u + 1013904223u;
    return (int)((state >> 8) % (uint32_t)n);
}

static void shuffle(Word *a, int n) {
    for (int i = n - 1; i > 0; i--) {
        int j = rnd(i + 1);
        Word t = a[i]; a[i] = a[j]; a[j] = t;
    }
}

static int read_words(const char *filename, Word **out) {
    FILE *f = fopen(filename, "r");
    if (!f) { fprintf(stderr, "cannot open %s\n", filename); exit(1); }
    int cap = 1024, n = 0;
    Word *words = malloc(cap * sizeof(Word));
    char line[256];
    while (fgets(line, sizeof line, f)) {
        size_t len = strlen(line);
        while (len > 0 && (line[len - 1] == '\n' || line[len - 1] == '\r' || line[len - 1] == ' ')) line[--len] = 0;
        if (len < 3 || len > N_COLS) continue;
        int ok = 1;
        for (size_t i = 0; i < len; i++) if (line[i] < 'a' || line[i] > 'z') { ok = 0; break; }
        if (!ok) continue;
        if (n == cap) { cap *= 2; words = realloc(words, cap * sizeof(Word)); }
        strcpy(words[n++].w, line);
    }
    fclose(f);
    *out = words;
    return n;
}

static void grid_init(Grid *g) {
    g->num_attempts = 0;
    g->nsol = 0;
    memset(g->cells, ' ', sizeof g->cells);
}

static int place_message(Grid *g, const char *msg) {
    char clean[64];
    int m = 0;
    for (; *msg; msg++) {
        char ch = *msg;
        if (ch >= 'a' && ch <= 'z') ch -= 32;
        if (ch >= 'A' && ch <= 'Z') clean[m++] = ch;
    }
    if (m > 0 && m < GRID_SIZE) {
        int gap_size = GRID_SIZE / m;
        for (int i = 0; i < m; i++) {
            int pos = i * gap_size + rnd(gap_size + 1);
            g->cells[pos / N_COLS][pos % N_COLS] = clean[i];
        }
        return m;
    }
    return 0;
}

static int try_location(Grid *g, const char *word, int direction, int pos) {
    int r = pos / N_COLS, c = pos % N_COLS;
    int length = (int)strlen(word);
    int dc = dirs[direction][0], dr = dirs[direction][1];

    /* check bounds */
    if ((dc == 1 && (length + c) > N_COLS) || (dc == -1 && (length - 1) > c) ||
        (dr == 1 && (length + r) > N_ROWS) || (dr == -1 && (length - 1) > r))
        return 0;

    int rr = r, cc = c, i = 0, overlaps = 0;

    /* check cells */
    while (i < length) {
        if (g->cells[rr][cc] != ' ' && g->cells[rr][cc] != word[i]) return 0;
        cc += dc; rr += dr; i++;
    }

    rr = r; cc = c; i = 0;
    /* place */
    while (i < length) {
        if (g->cells[rr][cc] == word[i]) overlaps++;
        else g->cells[rr][cc] = word[i];
        if (i < length - 1) { cc += dc; rr += dr; }
        i++;
    }

    int placed = length - overlaps;
    if (placed > 0 && g->nsol < MAX_SOL)
        snprintf(g->solutions[g->nsol++], 40, "%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr);
    return placed;
}

static int try_place_word(Grid *g, const char *word) {
    int rand_dir = rnd(8);
    int rand_pos = rnd(GRID_SIZE);
    for (int d = 0; d < 8; d++) {
        int direction = (d + rand_dir) % 8;
        for (int p = 0; p < GRID_SIZE; p++) {
            int pos = (p + rand_pos) % GRID_SIZE;
            int placed = try_location(g, word, direction, pos);
            if (placed > 0) return placed;
        }
    }
    return 0;
}

static void create_word_search(Grid *g, Word *words, int nwords) {
    int num_attempts = 0;
    while (num_attempts < 100) {
        num_attempts++;
        shuffle(words, nwords);
        grid_init(g);
        int message_len = place_message(g, "Rosetta Code");
        int target = GRID_SIZE - message_len;
        int cells_filled = 0;
        for (int k = 0; k < nwords; k++) {
            cells_filled += try_place_word(g, words[k].w);
            if (cells_filled == target) {
                if (g->nsol >= MIN_WORDS) { g->num_attempts = num_attempts; return; }
                break; /* grid is full but we didn't pack enough words, start over */
            }
        }
    }
}

static void print_result(const Grid *g) {
    if (g->num_attempts == 0) { printf("No grid to display\n"); return; }
    int size = g->nsol;
    printf("Attempts: %d\n", g->num_attempts);
    printf("Number of words: %d\n", size);
    printf("\n     0  1  2  3  4  5  6  7  8  9\n\n");
    for (int r = 0; r < N_ROWS; r++) {
        printf("%d   ", r);
        for (int c = 0; c < N_COLS; c++) printf(" %c ", g->cells[r][c]);
        printf("\n");
    }
    printf("\n");
    for (int i = 0; i + 1 < size; i += 2) printf("%s   %s\n", g->solutions[i], g->solutions[i + 1]);
    if (size % 2 == 1) printf("%s\n", g->solutions[size - 1]);
}

int main(void) {
    Word *words;
    int n = read_words("rsc/unixdict.txt", &words);
    static Grid g;
    create_word_search(&g, words, n);
    print_result(&g);
    free(words);
    return 0;
}
