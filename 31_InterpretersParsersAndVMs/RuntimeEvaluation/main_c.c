// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no C solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char *p;
static int va, vb;

static void fail(const char *msg) {
    fprintf(stderr, "eval error: %s\n", msg);
    exit(1);
}

static void ws(void) {
    while (*p == ' ') p++;
}

static int expr(void);

static int unary(void) {
    ws();
    if (*p == '-') {
        p++;
        return -unary();
    }
    if (isdigit((unsigned char)*p)) {
        int n = 0;
        while (isdigit((unsigned char)*p)) n = n * 10 + (*p++ - '0');
        return n;
    }
    if (isalpha((unsigned char)*p)) {
        char name[16];
        int n = 0;
        while (isalpha((unsigned char)*p) && n < 15) name[n++] = *p++;
        name[n] = 0;
        ws();
        if (strcmp(name, "abs") == 0) {
            if (*p != '(') fail("expected (");
            p++;
            int v = expr();
            ws();
            if (*p != ')') fail("expected )");
            p++;
            return v < 0 ? -v : v;
        }
        if (strcmp(name, "a") == 0) return va;
        if (strcmp(name, "b") == 0) return vb;
        fail("unknown name");
    }
    fail("unexpected character");
    return 0;
}

static int expr(void) {
    int v = unary();
    ws();
    while (*p == '*') {
        p++;
        v *= unary();
        ws();
    }
    return v;
}

static int evaluate(const char *src, int a, int b) {
    p = src;
    va = a;
    vb = b;
    int v = expr();
    if (*p != 0) fail("trailing input");
    return v;
}

int main(void) {
    int a = -5, b = 7;
    printf("%d\n", evaluate("abs(a * b)", a, b));
    return 0;
}
