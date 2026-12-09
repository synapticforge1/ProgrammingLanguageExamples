#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_WORD_LENGTH 100
#define MAX_WORDS 10000

typedef struct {
    char word[MAX_WORD_LENGTH];
    int length;
} Word;

int is_isogram(char *word) {
    int char_count[26] = {0};
    for (int i = 0; word[i]; i++) {
        if (word[i] >= 'a' && word[i] <= 'z') {
            char_count[word[i] - 'a']++;
            if (char_count[word[i] - 'a'] > 1) {
                return 0;
            }
        }
    }
    return 1;
}

int compare_words(const void *a, const void *b) {
    Word *wordA = (Word *)a;
    Word *wordB = (Word *)b;
    if (wordA->length == wordB->length) {
        return strcmp(wordA->word, wordB->word);
    }
    return wordB->length - wordA->length;
}

int main() {
    FILE *file = fopen("unixdict.txt", "r");
    if (file == NULL) {
        printf("Error opening file\n");
        return 1;
    }

    char line[MAX_WORD_LENGTH];
    Word words[MAX_WORDS];
    int word_count = 0;

    while (fgets(line, sizeof(line), file)) {
        line[strcspn(line, "\n")] = 0; // Remove newline character
        if (is_isogram(line)) {
            strcpy(words[word_count].word, line);
            words[word_count].length = strlen(line);
            word_count++;
        }
    }
    fclose(file);

    qsort(words, word_count, sizeof(Word), compare_words);

    printf("Isograms with more than 10 chars:\n");
    for (int i = 0; i < word_count; i++) {
        if (words[i].length > 10) {
            printf("%s\n", words[i].word);
        }
    }

    return 0;
}


