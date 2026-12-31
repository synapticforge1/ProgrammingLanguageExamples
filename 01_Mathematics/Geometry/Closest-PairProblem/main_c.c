// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution (cells of one third of a sampled distance, then the 3x3 cells around
// each point). C has no hash map, so a small open-addressing table stands in for the dict. The points come from the
// shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647; a coordinate is
// (state mod 100000000) / 1e6, x then y).
#include <stdio.h>
#include <stdlib.h>
#include <math.h>

typedef struct { double x, y; long long key; } XY;

typedef struct { long long *keys; int *vals; char *used; size_t mask; } Map;

static void map_init(Map *m, size_t n) {
    size_t cap = 16;
    while (cap < 2 * n) cap <<= 1;
    m->keys = malloc(cap * sizeof(long long));
    m->vals = malloc(cap * sizeof(int));
    m->used = calloc(cap, 1);
    m->mask = cap - 1;
}

static void map_free(Map *m) { free(m->keys); free(m->vals); free(m->used); }

static size_t map_slot(const Map *m, long long key) {
    size_t h = (size_t)(((unsigned long long)key * 0x9E3779B97F4A7C15ULL) >> 32) & m->mask;
    while (m->used[h] && m->keys[h] != key) h = (h + 1) & m->mask;
    return h;
}

static int map_get(const Map *m, long long key, int missing) {
    size_t h = map_slot(m, key);
    return m->used[h] ? m->vals[h] : missing;
}

static void map_set(Map *m, long long key, int val) {
    size_t h = map_slot(m, key);
    m->used[h] = 1;
    m->keys[h] = key;
    m->vals[h] = val;
}

static double distance(const XY *p1, const XY *p2) {
    double dx = p2->x - p1->x, dy = p2->y - p1->y;
    return sqrt(dx * dx + dy * dy);
}

static int closest_pair(XY *s, int n, XY *r1, XY *r2) {
    if (n < 2) return 0;
    const double scale = 100.0;
    double dxi = 0.0;
    XY *s2 = malloc(n * sizeof(XY));
    for (long long j = 1;; j++) {
        int rp = (int)(j % n);
        XY xi = s[rp];
        dxi = 2 * scale;
        for (int p = 0; p < n; p++) {
            if (p != rp) {
                double dq = distance(&xi, &s[p]);
                if (dq < dxi) dxi = dq;
            }
        }
        double inv_b = 3 / dxi;
        long long mx = (long long)(scale * inv_b) + 1;
        Map hm;
        map_init(&hm, n);
        for (int ip = 0; ip < n; ip++) {
            long long key = (long long)(s[ip].x * inv_b) * mx + (long long)(s[ip].y * inv_b);
            s[ip].key = key;
            map_set(&hm, key, map_get(&hm, key, 0) + 1);
        }
        int n2 = 0;
        long long nx[9] = {-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1};
        for (int i = 0; i < n; i++) {
            int nn = 0;
            for (int k = 0; k < 9; k++) {
                nn += map_get(&hm, s[i].key + nx[k], 0);
                if (nn > 1) {
                    s2[n2++] = s[i];
                    break;
                }
            }
        }
        map_free(&hm);
        if (n2 == 0) break;
        for (int i = 0; i < n2; i++) s[i] = s2[i];
        n = n2;
    }
    free(s2);
    double inv_b2 = 1 / dxi;
    long long mx2 = (long long)(scale * inv_b2) + 1;
    Map hm2;
    map_init(&hm2, n);
    int *next = malloc(n * sizeof(int));
    for (int i = n - 1; i >= 0; i--) {  // chains in ascending index order
        long long key = (long long)(s[i].x * inv_b2) * mx2 + (long long)(s[i].y * inv_b2);
        s[i].key = key;
        next[i] = map_get(&hm2, key, -1);
        map_set(&hm2, key, i);
    }
    double min = scale * 2;
    int found = 0;
    long long nx2[9] = {-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1};
    for (int ip = 0; ip < n; ip++) {
        for (int k = 0; k < 9; k++) {
            for (int iq = map_get(&hm2, s[ip].key + nx2[k], -1); iq >= 0; iq = next[iq]) {
                if (ip != iq) {
                    double d1 = distance(&s[ip], &s[iq]);
                    if (d1 < min) {
                        min = d1;
                        *r1 = s[ip];
                        *r2 = s[iq];
                        found = 1;
                    }
                }
            }
        }
    }
    free(next);
    map_free(&hm2);
    return found;
}

static long long state = 1;

static double coord(void) {
    state = state * 48271 % 2147483647;
    return (double)(state % 100000000) / 1e6;
}

int main(void) {
    const int n = 20000;
    XY *points = malloc(n * sizeof(XY));
    for (int i = 0; i < n; i++) {
        double x = coord();
        double y = coord();
        points[i].x = x;
        points[i].y = y;
        points[i].key = 0;
    }
    XY p1, p2;
    if (closest_pair(points, n, &p1, &p2)) {
        printf("Point 1: {X: %.6f, Y: %.6f}\n", p1.x, p1.y);
        printf("Point 2: {X: %.6f, Y: %.6f}\n", p2.x, p2.y);
        printf("Distance: %.10f\n", distance(&p1, &p2));
    }
    free(points);
    return 0;
}
