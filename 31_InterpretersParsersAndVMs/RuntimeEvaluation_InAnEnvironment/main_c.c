// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { const char *name; long long value; } Binding;
typedef struct { const char *s; const Binding *env; int envLen; } Parser;

static void skip(Parser *p) { while (*p->s == ' ') p->s++; }

static long long parsePower(Parser *p);

static long long parseAtom(Parser *p) {
    skip(p);
    if (isdigit((unsigned char)*p->s)) {
        long long v = 0;
        while (isdigit((unsigned char)*p->s)) v = v * 10 + (*p->s++ - '0');
        return v;
    }
    if (isalpha((unsigned char)*p->s) || *p->s == '_') {
        const char *start = p->s;
        while (isalnum((unsigned char)*p->s) || *p->s == '_') p->s++;
        size_t len = (size_t)(p->s - start);
        for (int i = 0; i < p->envLen; i++)
            if (strlen(p->env[i].name) == len && strncmp(p->env[i].name, start, len) == 0)
                return p->env[i].value;
        fprintf(stderr, "unbound name\n");
        exit(1);
    }
    if (*p->s == '(') {
        p->s++;
        long long v = parsePower(p);
        skip(p);
        if (*p->s != ')') { fprintf(stderr, "expected )\n"); exit(1); }
        p->s++;
        return v;
    }
    fprintf(stderr, "syntax error\n");
    exit(1);
}

// power := atom [ "**" power ]   (right associative)
static long long parsePower(Parser *p) {
    long long base = parseAtom(p);
    skip(p);
    if (p->s[0] == '*' && p->s[1] == '*') {
        p->s += 2;
        long long e = parsePower(p), r = 1;
        for (long long i = 0; i < e; i++) r *= base;
        return r;
    }
    return base;
}

static long long evalIn(const char *code, const Binding *env, int envLen) {
    Parser p = { code, env, envLen };
    long long v = parsePower(&p);
    skip(&p);
    if (*p.s != '\0') { fprintf(stderr, "trailing input\n"); exit(1); }
    return v;
}

static long long evalWithX(const char *code, long long a, long long b) {
    Binding envA[] = { { "x", a } };
    Binding envB[] = { { "x", b } };
    return evalIn(code, envB, 1) - evalIn(code, envA, 1);
}

int main(void) {
    printf("%lld\n", evalWithX("2 ** x", 3, 5));
    return 0;
}
