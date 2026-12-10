// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#define MAX_WORD 80
#define LETTERS 26
#define MAX_FOUND 1000

bool is_letter(char c) { return c >= 'a' && c <= 'z'; }

int letter_index(char c) { return c - 'a'; }

// Collects the words of the dictionary that fit the wheel (3 to 9 letters, with the central letter).
int word_wheel(const char* letters, char central, FILE* dict, char found[][MAX_WORD + 1]) {
    int n = 0;
    int max_count[LETTERS] = { 0 };
    for (const char* p = letters; *p; ++p) {
        char c = *p;
        if (is_letter(c))
            ++max_count[letter_index(c)];
    }
    char word[MAX_WORD + 1] = { 0 };
    while (fgets(word, MAX_WORD, dict)) {
        word[strcspn(word, "\r\n")] = '\0';
        int len = (int)strlen(word);
        if (len < 3 || len > 9)
            continue;
        int count[LETTERS] = { 0 };
        bool ok = true;
        for (const char* p = word; *p; ++p) {
            char c = *p;
            if (!is_letter(c) || ++count[letter_index(c)] > max_count[letter_index(c)]) {
                ok = false;
                break;
            }
        }
        if (ok && count[letter_index(central)] > 0 && n < MAX_FOUND)
            strcpy(found[n++], word);
    }
    return n;
}

int main(void) {
    FILE* in = fopen("rsc/unixdict.txt", "r");
    if (in == NULL) {
        perror("rsc/unixdict.txt");
        return 1;
    }
    static char found[MAX_FOUND][MAX_WORD + 1];
    int n = word_wheel("ndeokgelw", 'k', in, found);
    fclose(in);
    printf("Found %d words:\n", n);
    for (int i = 0; i < n; ++i)
        printf("%s\n", found[i]);
    return 0;
}
