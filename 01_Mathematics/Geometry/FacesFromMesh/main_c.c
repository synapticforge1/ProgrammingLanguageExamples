// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared test data. See ATTRIBUTION.md.
// Kept: the tuple and perimeter structs, exists, print_array, print_tuple_array and the edge-to-perimeter function names.
// Replaced with main_py.py's algorithm: same_face (the RC version ignores vertex order) and edge_to_perimeter_format (the RC
// version lists vertices in order of first appearance, which gives a wrong perimeter for F: [11, 23, 1, 17]).
#include <stdint.h>
#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

typedef int32_t i32;

struct tuple {
    int x, y;
};
typedef struct tuple tuple;

struct perimeter {
    int* arr;
    size_t len;
};
typedef struct perimeter perimeter;

bool exists(i32* arr, size_t arr_len, i32 val) {
    for (size_t i = 0; i < arr_len; i++) {
        if (arr[i] == val) { return true; }
    }

    return false;
}

void print_array(i32* arr, size_t arr_len) {
    printf("[");
    for (size_t i = 0; i < arr_len; i++) {
        printf("%d", arr[i]);
        if (i != arr_len - 1) {
            printf(", ");
        }
    }
    printf("]");
}

void print_tuple_array(tuple* arr, size_t arr_len) {
    printf("{");
    for (size_t i = 0; i < arr_len; i++) {
        printf("(%d, %d)", arr[i].x, arr[i].y);
        if (i != arr_len - 1) {
            printf(", ");
        }
    }
    printf("}");
}

// true when b is a rotation of a
bool rotation_equal(i32* a, i32* b, size_t n) {
    for (size_t r = 0; r < n; r++) {
        bool ok = true;
        for (size_t i = 0; i < n; i++) {
            if (a[(r + i) % n] != b[i]) { ok = false; break; }
        }
        if (ok) { return true; }
    }
    return false;
}

bool same_face(i32* f1, i32* f2, size_t f1_len, size_t f2_len) {
    if (f1_len != f2_len) { return false; }

    for (size_t i = 0; i < f1_len; i++) {
        if (!exists(f2, f2_len, f1[i]) || !exists(f1, f1_len, f2[i])) {
            return false;
        }
    }

    if (rotation_equal(f1, f2, f1_len)) { return true; }
    i32* rev = (i32*)malloc(sizeof(i32) * f2_len);
    for (size_t i = 0; i < f2_len; i++) { rev[i] = f2[f2_len - 1 - i]; }
    bool answer = rotation_equal(f1, rev, f1_len);
    free(rev);
    return answer;
}

int compare_tuple(const void* a, const void* b) {
    const tuple* p = (const tuple*)a;
    const tuple* q = (const tuple*)b;
    if (p->x != q->x) { return p->x < q->x ? -1 : 1; }
    if (p->y != q->y) { return p->y < q->y ? -1 : 1; }
    return 0;
}

// Returns the perimeter, or {NULL, 0} for an invalid edge format.
perimeter edge_to_perimeter_format(tuple* arr, size_t arr_len) {
    if (arr_len == 0) { return (perimeter){NULL, 0}; }

    tuple* edges = (tuple*)malloc(sizeof(tuple) * arr_len);
    memcpy(edges, arr, sizeof(tuple) * arr_len);
    qsort(edges, arr_len, sizeof(tuple), compare_tuple);

    i32* perimeter_arr = (i32*)malloc(sizeof(i32) * (arr_len + 2));
    size_t len = 0;
    perimeter_arr[len++] = edges[0].x;
    perimeter_arr[len++] = edges[0].y;
    i32 last = edges[0].y;
    tuple* rest = edges + 1;
    size_t left = arr_len - 1;

    while (left > 0) {
        bool found = false;
        for (size_t n = 0; n < left; n++) {
            i32 next;
            if (rest[n].x == last) { next = rest[n].y; }
            else if (rest[n].y == last) { next = rest[n].x; }
            else { continue; }
            perimeter_arr[len++] = next;
            last = next;
            memmove(rest + n, rest + n + 1, sizeof(tuple) * (left - n - 1));
            left--;
            found = true;
            break;
        }
        if (!found) {
            free(edges);
            free(perimeter_arr);
            return (perimeter){NULL, 0};
        }
    }

    free(edges);
    return (perimeter){perimeter_arr, len - 1};
}

int main() {
    i32 perimeter_q[] = {8, 1, 3};
    i32 perimeter_r[] = {1, 3, 8};

    i32 perimeter_u[] = {18, 8, 14, 10, 12, 17, 19};
    i32 perimeter_v[] = {8, 14, 10, 12, 17, 19, 18};

    printf("Perimeter format equality checks:\n");
    printf("  Q %s R\n", same_face(perimeter_q, perimeter_r, 3, 3) ? "==" : "!=");
    printf("  U %s V\n", same_face(perimeter_u, perimeter_v, 7, 7) ? "==" : "!=");

    printf("\nEdge to perimeter format translations:\n");

    tuple edge_format_e[] = {{1, 11}, {7, 11}, {1, 7}};
    tuple edge_format_f[] = {{11, 23}, {1, 17}, {17, 23}, {1, 11}};
    tuple edge_format_g[] = {{8, 14}, {17, 19}, {10, 12}, {10, 14}, {12, 17}, {8, 18}, {18, 19}};
    tuple edge_format_h[] = {{1, 3}, {9, 11}, {3, 11}, {1, 11}};
    tuple* faces[] = {edge_format_e, edge_format_f, edge_format_g, edge_format_h};
    size_t lens[] = {3, 4, 7, 4};
    const char* names = "EFGH";

    for (int k = 0; k < 4; k++) {
        tuple* shown = (tuple*)malloc(sizeof(tuple) * lens[k]);
        memcpy(shown, faces[k], sizeof(tuple) * lens[k]);
        qsort(shown, lens[k], sizeof(tuple), compare_tuple);
        printf("  %c: ", names[k]);
        print_tuple_array(shown, lens[k]);
        free(shown);
        perimeter converted = edge_to_perimeter_format(faces[k], lens[k]);
        printf("\n     -> ");
        if (converted.arr == NULL) {
            printf(">>>Error! Invalid edge format<<<");
        } else {
            print_array(converted.arr, converted.len);
            free(converted.arr);
        }
        printf("\n");
    }

    return 0;
}
