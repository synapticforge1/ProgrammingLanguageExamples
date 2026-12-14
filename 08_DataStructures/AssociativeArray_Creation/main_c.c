// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int gold, silver, bronze; } Triple;
typedef struct { const char *key; Triple value; int used; } Slot;

#define SLOTS 16
static Slot table[SLOTS];

static unsigned hash(const char *s) {
    unsigned h = 5381;
    while (*s) h = h * 33 + (unsigned char)*s++;
    return h;
}

/* Create or replace an entry (open addressing, linear probing). */
static void put(const char *key, Triple value) {
    unsigned i = hash(key) % SLOTS;
    while (table[i].used && strcmp(table[i].key, key) != 0) i = (i + 1) % SLOTS;
    table[i].key = key;
    table[i].value = value;
    table[i].used = 1;
}

static const Triple *get(const char *key) {
    unsigned i = hash(key) % SLOTS;
    while (table[i].used) {
        if (strcmp(table[i].key, key) == 0) return &table[i].value;
        i = (i + 1) % SLOTS;
    }
    return NULL;
}

int main(void) {
    const char *order[] = {"United States", "Soviet Union", "Great Britain", "Germany"};
    put("United States", (Triple){1072, 859, 749});
    put("Soviet Union", (Triple){473, 376, 355});
    put("Great Britain", (Triple){246, 276, 284});
    put("Germany", (Triple){252, 260, 270});

    for (int i = 0; i < 4; i++) {
        const Triple *t = get(order[i]);
        printf("%s: Triple(gold=%d, silver=%d, bronze=%d)\n", order[i], t->gold, t->silver, t->bronze);
    }
    return 0;
}
