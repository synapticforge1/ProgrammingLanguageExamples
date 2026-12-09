#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    int gold;
    int silver;
    int bronze;
} MedalCount;

typedef struct {
    char *key;
    MedalCount value;
} HashMapItem;

typedef struct {
    HashMapItem *items;
    size_t size;
    size_t capacity;
} HashMap;

HashMap *hash_map_new(size_t initial_capacity) {
    HashMap *map = malloc(sizeof(HashMap));
    map->size = 0;
    map->capacity = initial_capacity;
    map->items = malloc(sizeof(HashMapItem) * initial_capacity);
    return map;
}

void hash_map_insert(HashMap *map, const char *key, MedalCount value) {
    if (map->size >= map->capacity) {
        // Simple resizing strategy for the sake of example
        map->capacity *= 2;
        map->items = realloc(map->items, sizeof(HashMapItem) * map->capacity);
    }
    map->items[map->size].key = strdup(key);
    map->items[map->size].value = value;
    map->size++;
}

void hash_map_free(HashMap *map) {
    for (size_t i = 0; i < map->size; i++) {
        free(map->items[i].key);
    }
    free(map->items);
    free(map);
}

void print_medal_count(const MedalCount *medal_count) {
    printf("(%d, %d, %d)", medal_count->gold, medal_count->silver, medal_count->bronze);
}

void print_hash_map(const HashMap *map) {
    printf("{");
    for (size_t i = 0; i < map->size; i++) {
        if (i > 0) {
            printf(", ");
        }
        printf("\"%s\": ", map->items[i].key);
        print_medal_count(&map->items[i].value);
    }
    printf("}\n");
}

int main() {
    HashMap *olympic_medals = hash_map_new(10);
    hash_map_insert(olympic_medals, "United States", (MedalCount){1072, 859, 749});
    hash_map_insert(olympic_medals, "Soviet Union", (MedalCount){473, 376, 355});
    hash_map_insert(olympic_medals, "Great Britain", (MedalCount){246, 276, 284});
    hash_map_insert(olympic_medals, "Germany", (MedalCount){252, 260, 270});
    
    print_hash_map(olympic_medals);
    
    hash_map_free(olympic_medals);
    return 0;
}


