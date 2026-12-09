#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    int gold;
    int silver;
    int bronze;
} Medals;

typedef struct Node {
    char *key;
    Medals value;
    struct Node *next;
} Node;

typedef struct {
    Node **buckets;
    int size;
} HashMap;

unsigned int hash(const char *str) {
    unsigned int hash = 0;
    while (*str) {
        hash = 31 * hash + *str++;
    }
    return hash;
}

HashMap *create_hashmap(int size) {
    HashMap *map = (HashMap *)malloc(sizeof(HashMap));
    map->size = size;
    map->buckets = (Node **)malloc(sizeof(Node *) * size);
    for (int i = 0; i < size; i++) {
        map->buckets[i] = NULL;
    }
    return map;
}

void insert(HashMap *map, const char *key, Medals value) {
    unsigned int bucket = hash(key) % map->size;
    Node *new_node = (Node *)malloc(sizeof(Node));
    new_node->key = strdup(key);
    new_node->value = value;
    new_node->next = map->buckets[bucket];
    map->buckets[bucket] = new_node;
}

Medals *get(HashMap *map, const char *key) {
    unsigned int bucket = hash(key) % map->size;
    Node *node = map->buckets[bucket];
    while (node) {
        if (strcmp(node->key, key) == 0) {
            return &node->value;
        }
        node = node->next;
    }
    return NULL;
}

void free_hashmap(HashMap *map) {
    for (int i = 0; i < map->size; i++) {
        Node *node = map->buckets[i];
        while (node) {
            Node *temp = node;
            node = node->next;
            free(temp->key);
            free(temp);
        }
    }
    free(map->buckets);
    free(map);
}

int main() {
    HashMap *olympic_medals = create_hashmap(10);
    Medals us_medals = {1072, 859, 749};
    Medals su_medals = {473, 376, 355};
    Medals gb_medals = {246, 276, 284};
    Medals de_medals = {252, 260, 270};

    insert(olympic_medals, "United States", us_medals);
    insert(olympic_medals, "Soviet Union", su_medals);
    insert(olympic_medals, "Great Britain", gb_medals);
    insert(olympic_medals, "Germany", de_medals);

    for (int i = 0; i < olympic_medals->size; i++) {
        Node *node = olympic_medals->buckets[i];
        while (node) {
            printf("%s has had %d gold medals, %d silver medals, and %d bronze medals\n",
                   node->key, node->value.gold, node->value.silver, node->value.bronze);
            node = node->next;
        }
    }

    free_hashmap(olympic_medals);
    return 0;
}


