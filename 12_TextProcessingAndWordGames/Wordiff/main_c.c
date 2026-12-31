// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Interactive game, run with a fixed script so the output is the same every time: the players'
   line and the moves come from scripted_input instead of the keyboard, and the start word is fixed. */
static const char *START_WORD = "boat";
static const char *scripted_input[] = {"alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"};
static int script_pos = 0;

/* Stand-in for fgets(stdin): print the prompt and the next scripted line. */
static const char *read_line(const char *prompt) {
    const char *line = scripted_input[script_pos++];
    printf("%s%s\n", prompt, line);
    return line;
}

/* ---- the dictionary: a hash set of lower-case words of three or more a-z letters ---- */
static char **table = NULL;
static size_t table_size = 0, dic_count = 0;
static char **dic_words = NULL; /* every distinct word, in file order */

static unsigned long hash_str(const char *s) {
    unsigned long h = 5381;
    while (*s) h = h * 33 + (unsigned char)*s++;
    return h;
}

static int dic_has(const char *w) {
    size_t i = hash_str(w) & (table_size - 1);
    while (table[i]) {
        if (strcmp(table[i], w) == 0) return 1;
        i = (i + 1) & (table_size - 1);
    }
    return 0;
}

static void dic_add(const char *w) {
    size_t i = hash_str(w) & (table_size - 1);
    while (table[i]) {
        if (strcmp(table[i], w) == 0) return;
        i = (i + 1) & (table_size - 1);
    }
    table[i] = strdup(w);
    dic_words[dic_count++] = table[i];
}

static void load_dictionary(const char *fname) {
    FILE *f = fopen(fname, "r");
    if (!f) {
        printf("File not found: %s\n", fname);
        return;
    }
    table_size = 1 << 20;
    table = calloc(table_size, sizeof(char *));
    dic_words = malloc(table_size * sizeof(char *));
    char line[256];
    while (fgets(line, sizeof line, f)) {
        size_t n = strlen(line);
        while (n > 0 && isspace((unsigned char)line[n - 1])) line[--n] = 0;
        char *s = line;
        while (*s && isspace((unsigned char)*s)) s++;
        int ok = strlen(s) >= 3;
        for (char *p = s; *p; p++) {
            *p = (char)tolower((unsigned char)*p);
            if (*p < 'a' || *p > 'z') ok = 0;
        }
        if (ok) dic_add(s);
    }
    fclose(f);
}

static int in_history(const char **wordiffs, int count, const char *w) {
    for (int i = 0; i < count; i++)
        if (strcmp(wordiffs[i], w) == 0) return 1;
    return 0;
}

static int is_wordiff(const char **wordiffs, int count, const char *word, int comment) {
    if (!dic_has(word)) {
        if (comment) puts("That word is not in my dictionary");
        return 0;
    }
    if (in_history(wordiffs, count, word)) {
        if (comment) puts("That word was already used.");
        return 0;
    }
    const char *prev = wordiffs[count - 1];
    size_t wl = strlen(word), pl = strlen(prev);
    char tmp[256];
    if (wl < pl) {
        int ans = 0;
        for (size_t i = 0; i < pl && !ans; i++) {
            memcpy(tmp, prev, i);
            strcpy(tmp + i, prev + i + 1);
            ans = strcmp(tmp, word) == 0;
        }
        if (!ans && comment) puts("Word is not derived by removal of one letter.");
        return ans;
    } else if (wl > pl) {
        int diff[26] = {0};
        for (const char *p = word; *p; p++) diff[*p - 'a']++;
        for (const char *p = prev; *p; p++) diff[*p - 'a']--;
        int extra = 0;
        for (int i = 0; i < 26; i++)
            if (diff[i] > 0) extra += diff[i];
        if (extra != 1) {
            if (comment) puts("More than one character insertion difference.");
            return 0;
        }
        int ans = 0;
        for (size_t i = 0; i < wl && !ans; i++) {
            memcpy(tmp, word, i);
            strcpy(tmp + i, word + i + 1);
            ans = strcmp(tmp, prev) == 0;
        }
        if (!ans && comment) puts("Word is not derived by insertion of one letter.");
        return ans;
    }
    int diffcount = 0;
    for (size_t i = 0; i < wl; i++)
        if (word[i] != prev[i]) diffcount++;
    if (diffcount != 1) {
        if (comment) puts("More or less than exactly one character changed.");
        return 0;
    }
    return 1;
}

static int cmp_str(const void *a, const void *b) {
    return strcmp(*(const char *const *)a, *(const char *const *)b);
}

int main(void) {
    puts("--- WELCOME TO WORDIFF ---");
    puts("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
    puts("Example: CAT -> COAT -> BOAT -> BOT");
    puts("--------------------------");

    puts("Initializing dictionary...");
    load_dictionary("rsc/words.txt");
    if (dic_count == 0) {
        puts("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
        return 0;
    }

    /* The start word must be three or four letters long */
    if (!dic_has(START_WORD) || (strlen(START_WORD) != 3 && strlen(START_WORD) != 4)) {
        puts("bad start word");
        return 1;
    }
    const char *wordiffs[64];
    int count = 0;
    wordiffs[count++] = START_WORD;

    /* players */
    char names[256];
    strncpy(names, read_line("Space separated list of contestants (leave empty for single player): "), sizeof names - 1);
    names[sizeof names - 1] = 0;
    char players[16][64];
    int nplayers = 0;
    for (char *tok = strtok(names, " \t"); tok && nplayers < 16; tok = strtok(NULL, " \t")) {
        snprintf(players[nplayers], sizeof players[0], "%s", tok);
        players[nplayers][0] = (char)toupper((unsigned char)players[nplayers][0]);
        for (char *p = players[nplayers] + 1; *p; p++) *p = (char)tolower((unsigned char)*p);
        nplayers++;
    }
    if (nplayers == 0) snprintf(players[nplayers++], sizeof players[0], "User");
    printf("\nStarting word: %s\n", START_WORD);

    for (int turn = 0;; turn++) {
        const char *name = players[turn % nplayers];
        char prompt[128];
        snprintf(prompt, sizeof prompt, "%s (%s): ", name, wordiffs[count - 1]);
        char *word = strdup(read_line(prompt));
        for (char *p = word; *p; p++) *p = (char)tolower((unsigned char)*p);
        if (is_wordiff(wordiffs, count, word, 1)) {
            wordiffs[count++] = word;
        } else {
            printf("\nGAME OVER %s!\n", name);
            /* valid alternative words, in alphabetical order, at most ten of them */
            const char **found = malloc(dic_count * sizeof(char *));
            size_t nfound = 0;
            for (size_t i = 0; i < dic_count; i++)
                if (!in_history(wordiffs, count, dic_words[i]) && is_wordiff(wordiffs, count, dic_words[i], 0))
                    found[nfound++] = dic_words[i];
            qsort(found, nfound, sizeof(char *), cmp_str);
            if (nfound > 0) {
                fputs("You could have used: ", stdout);
                for (size_t i = 0; i < nfound && i < 10; i++) printf("%s%s", i ? ", " : "", found[i]);
                putchar('\n');
            }
            break;
        }
    }
    return 0;
}
