#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    char** words;
    int size;
} MutableList;

typedef struct {
    char* key;
    MutableList* value;
} KeyValuePair;

typedef struct {
    KeyValuePair** pairs;
    int size;
} MutableMap;

char* readTextFromURL(const char* url) {
    // Code to read text from URL
    return NULL;
}

char** splitString(const char* str, const char* delimiter, int* size) {
    // Code to split string into array of strings
    return NULL;
}

char* sortString(const char* str) {
    // Code to sort characters in a string
    return NULL;
}

MutableList* createMutableList() {
    MutableList* list = (MutableList*)malloc(sizeof(MutableList));
    list->words = NULL;
    list->size = 0;
    return list;
}

void addWordToList(MutableList* list, const char* word) {
    list->words = (char**)realloc(list->words, (list->size + 1) * sizeof(char*));
    list->words[list->size] = strdup(word);
    list->size++;
}

MutableMap* createMutableMap() {
    MutableMap* map = (MutableMap*)malloc(sizeof(MutableMap));
    map->pairs = NULL;
    map->size = 0;
    return map;
}

MutableList* getValueFromMap(MutableMap* map, const char* key) {
    for (int i = 0; i < map->size; i++) {
        if (strcmp(map->pairs[i]->key, key) == 0) {
            return map->pairs[i]->value;
        }
    }
    return NULL;
}

void putValueInMap(MutableMap* map, const char* key, MutableList* value) {
    map->pairs = (KeyValuePair**)realloc(map->pairs, (map->size + 1) * sizeof(KeyValuePair*));
    map->pairs[map->size] = (KeyValuePair*)malloc(sizeof(KeyValuePair));
    map->pairs[map->size]->key = strdup(key);
    map->pairs[map->size]->value = value;
    map->size++;
}

int getMaxValue(MutableMap* map) {
    int max = 0;
    for (int i = 0; i < map->size; i++) {
        if (map->pairs[i]->value->size > max) {
            max = map->pairs[i]->value->size;
        }
    }
    return max;
}

void printList(MutableList* list) {
    for (int i = 0; i < list->size; i++) {
        printf("%s\n", list->words[i]);
    }
}

int main() {
    const char* url = "http://wiki.puzzlers.org/pub/wordlists/unixdict.txt";
    char* text = readTextFromURL(url);
    char** words = splitString(text, "\n", NULL);
    MutableMap* anagram = createMutableMap();
    for (int i = 0; i < sizeof(words) / sizeof(words[0]); i++) {
        char* word = words[i];
        char* sortedWord = sortString(word);
        MutableList* list = getValueFromMap(anagram, sortedWord);
        if (list == NULL) {
            list = createMutableList();
            putValueInMap(anagram, sortedWord, list);
        }
        addWordToList(list, word);
    }
    int count = getMaxValue(anagram);
    for (int i = 0; i < anagram->size; i++) {
        MutableList* list = anagram->pairs[i]->value;
        if (list->size >= count) {
            printList(list);
        }
    }
    return 0;
}


