#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

#define VECTOR_INIT_CAPACITY 4

typedef struct Vector {
    void **items;
    int capacity;
    int total;
} Vector;

void vector_init(Vector *v) {
    v->capacity = VECTOR_INIT_CAPACITY;
    v->total = 0;
    v->items = malloc(sizeof(void *) * v->capacity);
}

int vector_total(Vector *v) {
    return v->total;
}

static void vector_resize(Vector *v, int capacity) {
    void **items = realloc(v->items, sizeof(void *) * capacity);
    if (items) {
        v->items = items;
        v->capacity = capacity;
    }
}

void vector_add(Vector *v, void *item) {
    if (v->capacity == v->total)
        vector_resize(v, v->capacity * 2);
    v->items[v->total++] = item;
}

void *vector_get(Vector *v, int index) {
    if (index >= 0 && index < v->total)
        return v->items[index];
    return NULL;
}

void vector_free(Vector *v) {
    free(v->items);
}

typedef struct Combo {
    int data_len;
    int chunk_len;
    unsigned int min;
    unsigned int mask;
    Vector data;
} Combo;

Combo combo_new(int chunk_len, Vector data) {
    int d_len = vector_total(&data);
    unsigned int min = pow(2, chunk_len) - 1;
    unsigned int max = pow(2, d_len) - pow(2, (d_len - chunk_len));
    Combo c = {d_len, chunk_len, min, max, data};
    return c;
}

Vector combo_get_chunk(Combo *c) {
    Vector chunk;
    vector_init(&chunk);
    for (int i = 0; i < c->data_len; i++) {
        if ((c->mask >> i) & 1) {
            vector_add(&chunk, vector_get(&c->data, i));
        }
    }
    return chunk;
}

int combo_next(Combo *c, Vector *chunk) {
    while (c->mask >= c->min) {
        int count = 0;
        unsigned int mask = c->mask;
        while (mask) {
            count += mask & 1;
            mask >>= 1;
        }
        if (count == c->chunk_len) {
            *chunk = combo_get_chunk(c);
            c->mask--;
            return 1;
        }
        c->mask--;
    }
    return 0;
}

void print_vector(Vector *v, void (*print_item)(void *)) {
    for (int i = 0; i < vector_total(v); i++) {
        print_item(vector_get(v, i));
        if (i < vector_total(v) - 1) printf(", ");
    }
    printf("\n");
}

void print_int(void *n) {
    printf("%d", *(int *)n);
}

void print_char_ptr(void *s) {
    printf("%s", (char *)s);
}

int main() {
    Vector v1;
    vector_init(&v1);
    for (int i = 1; i <= 5; i++) {
        int *item = malloc(sizeof(int));
        *item = i;
        vector_add(&v1, item);
    }
    Combo combo1 = combo_new(3, v1);
    Vector chunk;
    while (combo_next(&combo1, &chunk)) {
        print_vector(&chunk, print_int);
        vector_free(&chunk);
    }
    vector_free(&v1);

    Vector v2;
    vector_init(&v2);
    char *items[] = {"A", "B", "C", "D", "E"};
    for (int i = 0; i < 5; i++) {
        vector_add(&v2, items[i]);
    }
    Combo combo2 = combo_new(3, v2);
    while (combo_next(&combo2, &chunk)) {
        print_vector(&chunk, print_char_ptr);
        vector_free(&chunk);
    }
    vector_free(&v2);

    return 0;
}