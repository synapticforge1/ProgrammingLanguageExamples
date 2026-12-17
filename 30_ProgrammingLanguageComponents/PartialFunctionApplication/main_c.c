// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (the Rosetta Code C solution compiles a shared library with cc and dlopen at run time, which cannot run here). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>

typedef int (*func)(int);

/* fs(f, x): apply f to every element of x */
static void fs(func f, const int *x, int n, int *out) {
    for (int i = 0; i < n; i++) out[i] = f(x[i]);
}

/* A partially applied fs: the function argument is bound, the sequence is still to come. */
typedef struct { func f; } fs_partial;

static fs_partial partial(func g) {
    fs_partial p = { g };
    return p;
}

static void call_partial(fs_partial p, const int *x, int n, int *out) {
    fs(p.f, x, n, out);
}

static int f1(int a) { return a * 2; }
static int f2(int a) { return a * a; }

static void show(const int *a, int n) {
    putchar('[');
    for (int i = 0; i < n; i++) printf(i ? ", %d" : "%d", a[i]);
    puts("]");
}

int main(void) {
    fs_partial fsf1 = partial(f1);
    fs_partial fsf2 = partial(f2);
    int s[] = { 1, 2, 3, 4 };
    int r[4];

    call_partial(fsf1, s, 4, r);
    show(r, 4);
    call_partial(fsf2, s, 4, r);
    show(r, 4);
    return 0;
}
