// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D99): the word lists grow with the file (they held 100000 words and overflowed).
#include <stdio.h>
#include <stdbool.h>
#include <string.h>
#include <stdlib.h>

#define MAX_LEN 256

char **words, **isograms;
char buffer[MAX_LEN];

int countChar(const char* s, char c) {
    int res = 0;
    for ( ; *s; s++)
        if (*s == c)
            res++;
    return res;
}

bool isIsogram(const char* s) {
    int firstCount;
    const char* p;
    
    firstCount = countChar(s, s[0]);
    for (p = s; *p; p++)
        if (countChar(s, *p) != firstCount)
            return false;
    return true;
}

int isogramLevel(const char* s) {
    return countChar(s, s[0]);
}

int compare(const void* a, const void* b)
{
    const char* str_a = *(const char**)a;
    const char* str_b = *(const char**)b;
    if (isogramLevel(str_a) < isogramLevel(str_b)) return 1;
    if (isogramLevel(str_a) > isogramLevel(str_b)) return -1;
    if (strlen(str_a) < strlen(str_b)) return 1;
    if (strlen(str_a) > strlen(str_b)) return -1;
    return strcmp(str_a, str_b);
}

// Prints isograms[from..to) as a Python-style list: ['a', 'b']
void printList(int from, int to) {
    printf("[");
    for (int i = from; i < to; i++)
        printf("%s'%s'", i > from ? ", " : "", isograms[i]);
    printf("]\n");
}

int main() {
    int wordCount = 0, maxWords = 0, isogramCount, i;
    FILE *fp = fopen("rsc/unixdict.txt", "r");

    if (fp == NULL) {
        printf("Error: could not open rsc/unixdict.txt\n");
        return 1;
    }
    while (fgets(buffer, sizeof(buffer), fp)) {
        buffer[strcspn(buffer, "\r\n")] = '\0';
        if (buffer[0] == '\0') continue;
        if (wordCount == maxWords) {
            maxWords += 50000;
            words = realloc(words, maxWords * sizeof(char*));
            if (words == NULL) { printf("Error: out of memory\n"); return 1; }
        }
        words[wordCount] = malloc(strlen(buffer) + 1);
        strcpy(words[wordCount], buffer);
        wordCount++;
    }

    fclose(fp);

    isograms = malloc((wordCount + 1) * sizeof(char*));
    if (isograms == NULL) { printf("Error: out of memory\n"); return 1; }
    isogramCount = 0;
    for (i = 0; i < wordCount; i++)
        if (isIsogram(words[i]) && isogramLevel(words[i]) > 1)
            isograms[isogramCount++] = words[i];

    qsort(isograms, isogramCount, sizeof(char*), compare);

    // One line per n, from the largest n down
    for (i = 0; i < isogramCount; ) {
        int n = isogramLevel(isograms[i]), j = i;
        while (j < isogramCount && isogramLevel(isograms[j]) == n)
            j++;
        printf("(%d) %d-isograms: ", j - i, n);
        printList(i, j);
        i = j;
    }

    isogramCount = 0;
    for (i = 0; i < wordCount; i++)
        if (isIsogram(words[i]) && isogramLevel(words[i]) == 1 && strlen(words[i]) > 10)
            isograms[isogramCount++] = words[i];

    qsort(isograms, isogramCount, sizeof(char*), compare);

    printf("\n");
    printf("(%d) heterograms with more than 10 chars:\n", isogramCount);
    printList(0, isogramCount);

    for (i = 0; i < wordCount; i++)
        free(words[i]);
    free(words);
    free(isograms);
    return 0;
}
