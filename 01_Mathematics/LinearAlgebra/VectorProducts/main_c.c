// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Its arrays.h helper library is not available, so the vectors are plain structs of integers and the output follows main_py.py.
#include <stdio.h>

typedef struct { long long x, y, z; } vec3;

static long long dot3(vec3 a, vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }

static vec3 cross3(vec3 a, vec3 b) {
    vec3 r = { a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x };
    return r;
}

static long long scalar_triple(vec3 a, vec3 b, vec3 c) { return dot3(a, cross3(b, c)); }

static vec3 vector_triple(vec3 a, vec3 b, vec3 c) { return cross3(a, cross3(b, c)); }

static void out_vec(vec3 v) { printf("(%lld, %lld, %lld)", v.x, v.y, v.z); }

int main(void) {
    vec3 a = { 3, 4, 5 };
    vec3 b = { 4, 3, 5 };
    vec3 c = { -5, -12, -13 };

    printf("a = "); out_vec(a);
    printf(";  b = "); out_vec(b);
    printf(";  c = "); out_vec(c);
    printf("\n");
    printf("a . b = %lld\n", dot3(a, b));
    printf("a x b = "); out_vec(cross3(a, b)); printf("\n");
    printf("a . (b x c) = %lld\n", scalar_triple(a, b, c));
    printf("a x (b x c) = "); out_vec(vector_triple(a, b, c)); printf("\n");
    return 0;
}
