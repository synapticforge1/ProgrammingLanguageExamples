// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (Textonyms_c.c), adapted to the shared test data (no GLib: plain arrays and qsort). See ATTRIBUTION.md.
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define LOCAL_PATH "rsc/unixdict.txt"

char text_char(char c) {
    switch (c) {
    case 'a': case 'b': case 'c':
        return '2';
    case 'd': case 'e': case 'f':
        return '3';
    case 'g': case 'h': case 'i':
        return '4';
    case 'j': case 'k': case 'l':
        return '5';
    case 'm': case 'n': case 'o':
        return '6';
    case 'p': case 'q': case 'r': case 's':
        return '7';
    case 't': case 'u': case 'v':
        return '8';
    case 'w': case 'x': case 'y': case 'z':
        return '9';
    default:
        return 0;
    }
}

bool text_string(const char* word, char* text, size_t cap) {
    size_t n = strlen(word);
    if (n + 1 > cap)
        return false;
    for (size_t i = 0; i < n; ++i) {
        char c = text_char(word[i]);
        if (c == 0)
            return false;
        text[i] = c;
    }
    text[n] = 0;
    return true;
}

typedef struct entry_tag {
    char text[64];
    const char* word;
    int index;
} entry_t;

int compare_entries(const void* p1, const void* p2) {
    const entry_t* e1 = p1;
    const entry_t* e2 = p2;
    int c = strcmp(e1->text, e2->text);
    if (c != 0)
        return c;
    return e1->index - e2->index;
}

entry_t* entries;
int nentries;

// first entry with the given digit text, or -1
int find_group(const char* text) {
    int lo = 0, hi = nentries;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (strcmp(entries[mid].text, text) < 0)
            lo = mid + 1;
        else
            hi = mid;
    }
    if (lo < nentries && strcmp(entries[lo].text, text) == 0)
        return lo;
    return -1;
}

void print_group(int start) {
    for (int i = start; i < nentries && strcmp(entries[i].text, entries[start].text) == 0; ++i) {
        if (i > start)
            printf(", ");
        printf("%s", entries[i].word);
    }
}

int main(void) {
    FILE* f = fopen(LOCAL_PATH, "rb");
    if (f == NULL) {
        fprintf(stderr, "Error: The file '%s' was not found.\n", LOCAL_PATH);
        return 1;
    }
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    char* data = malloc(size + 1);
    size = (long)fread(data, 1, size, f);
    data[size] = 0;
    fclose(f);

    int total = 0, reject = 0;
    entries = malloc(sizeof(entry_t) * (size / 2 + 1));
    for (char* p = strtok(data, " \t\r\n"); p != NULL; p = strtok(NULL, " \t\r\n")) {
        for (char* q = p; *q; ++q)
            *q = (char)tolower((unsigned char)*q);
        total++;
        entry_t* e = &entries[nentries];
        if (text_string(p, e->text, sizeof e->text)) {
            e->word = p;
            e->index = nentries;
            nentries++;
        } else {
            reject++;
        }
    }
    qsort(entries, nentries, sizeof(entry_t), compare_entries);

    int combos = 0, textonyms = 0, most = 0;
    for (int i = 0; i < nentries;) {
        int j = i;
        while (j < nentries && strcmp(entries[j].text, entries[i].text) == 0)
            ++j;
        combos++;
        if (j - i > 1)
            textonyms++;
        if (j - i > most)
            most = j - i;
        i = j;
    }

    printf("Read %d words from '%s'\n", total, LOCAL_PATH);
    printf("\nThere are %d words in %s which can be represented by the Textonyms mapping.\n",
           total - reject, LOCAL_PATH);
    printf("They require %d digit combinations to represent them.\n", combos);
    printf("%d digit combinations represent Textonyms.\n", textonyms);
    printf("\nThe numbers mapping to the most words map to %d words each:\n", most);
    for (int i = 0; i < nentries;) {
        int j = i;
        while (j < nentries && strcmp(entries[j].text, entries[i].text) == 0)
            ++j;
        if (j - i == most) {
            printf("  %s maps to: ", entries[i].text);
            print_group(i);
            printf("\n");
        }
        i = j;
    }

    // Interactive conversions: fixed moves instead of stdin, so the output is deterministic
    const char* script[] = {"269", "paw", "home", "12", "9999999999", ""};
    for (size_t s = 0; s < sizeof script / sizeof script[0]; ++s) {
        const char* inp = script[s];
        printf("\nType a number or a word to get the translation and textonyms: %s\n", inp);
        if (*inp == 0) {
            printf("Thank you\n");
            break;
        }
        bool digits = true, letters = true;
        for (const char* c = inp; *c; ++c) {
            if (*c < '2' || *c > '9')
                digits = false;
            if (text_char(*c) == 0)
                letters = false;
        }
        if (digits) {
            int g = find_group(inp);
            if (g >= 0) {
                printf("  Number %s has the following textonyms in the dictionary: ", inp);
                print_group(g);
                printf("\n");
            } else {
                printf("  Number %s has no textonyms in the dictionary.\n", inp);
            }
        } else if (letters) {
            char num[64];
            text_string(inp, num, sizeof num);
            int g = find_group(num);
            bool in_dict = false;
            for (int i = g; g >= 0 && i < nentries && strcmp(entries[i].text, num) == 0; ++i)
                if (strcmp(entries[i].word, inp) == 0)
                    in_dict = true;
            printf("  Word %s is%s in the dictionary and is number %s with textonyms: ",
                   inp, in_dict ? "" : "n't", num);
            if (g >= 0)
                print_group(g);
            printf("\n");
        } else {
            printf("  I don't understand '%s'\n", inp);
        }
    }
    return 0;
}
