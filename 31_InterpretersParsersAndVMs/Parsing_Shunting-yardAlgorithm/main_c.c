// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for zig's Windows C toolchain (no regex.h: the same patterns are matched by small hand-written functions) and the shared output. See ATTRIBUTION.md.
#include <sys/types.h>
#include <stdio.h>
#include <string.h>

typedef struct {
    const char *s;
    int len, prec, assoc;
} str_tok_t;

/* A pattern is a literal (lit) or a matcher function (fn); both return the match length or -1. */
typedef struct {
    const char * str;   /* the regular expression of the original, kept as documentation */
    int assoc, prec;
    const char * lit;
    int (*fn)(const char *);
} pat_t;

enum assoc { A_NONE, A_L, A_R };
pat_t pat_eos = {"", A_NONE, 0};

pat_t pat_ops[] = {
    {"^\\)",    A_NONE, -1, ")"},
    {"^\\*\\*", A_R, 3, "**"},
    {"^\\^",    A_R, 3, "^"},
    {"^\\*",    A_L, 2, "*"},
    {"^/",      A_L, 2, "/"},
    {"^\\+",    A_L, 1, "+"},
    {"^-",      A_L, 1, "-"},
    {0}
};

static int digits(const char *s)
{
    int n = 0;
    while (s[n] >= '0' && s[n] <= '9') n++;
    return n;
}

/* ^[-+]?[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)? */
static int match_number(const char *s)
{
    int i = 0, a, b;
    if (s[i] == '-' || s[i] == '+') i++;
    a = digits(s + i);
    if (s[i + a] == '.' && (b = digits(s + i + a + 1)) > 0)
        i += a + 1 + b;
    else if (a > 0)
        i += a;
    else
        return -1;
    if (s[i] == 'e' || s[i] == 'E') {
        int j = i + 1;
        if (s[j] == '-' || s[j] == '+') j++;
        if ((b = digits(s + j)) > 0) i = j + b;
    }
    return i;
}

/* ^[a-zA-Z_][a-zA-Z_0-9]* */
static int match_name(const char *s)
{
    int i = 0;
    if (!((s[0] >= 'a' && s[0] <= 'z') || (s[0] >= 'A' && s[0] <= 'Z') || s[0] == '_')) return -1;
    while ((s[i] >= 'a' && s[i] <= 'z') || (s[i] >= 'A' && s[i] <= 'Z') || s[i] == '_' || (s[i] >= '0' && s[i] <= '9')) i++;
    return i;
}

pat_t pat_arg[] = {
    {"^[-+]?[0-9]*\\.?[0-9]+([eE][-+]?[0-9]+)?", A_NONE, 0, 0, match_number},
    {"^[a-zA-Z_][a-zA-Z_0-9]*", A_NONE, 0, 0, match_name},
    {"^\\(", A_L, -1, "("},
    {0}
};

str_tok_t stack[256]; /* assume these are big enough */
str_tok_t queue[256];
str_tok_t shown[256]; /* what the table shows as the operator stack: the stack plus the parentheses */
int l_queue, l_stack, l_shown;
#define qpush(x) queue[l_queue++] = x
#define spush(x) (stack[l_stack++] = x, shown[l_shown++] = x)
#define spop()   (l_shown--, stack[--l_stack])

/* the steps: token, action, RPN output, operator stack, notes */
char table[64][5][128] = {{"TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"}};
int n_rows = 1;

void row(const char *v, int vlen, const char *action, const char *note)
{
    int i, n;
    char (*r)[128] = table[n_rows++];
    snprintf(r[0], 128, "%.*s", vlen, v);
    snprintf(r[1], 128, "%s", action);
    for (i = n = 0; i < l_queue; i++)
        n += snprintf(r[2] + n, 128 - n, "%s%.*s", i ? " " : "", queue[i].len, queue[i].s);
    for (i = n = 0; i < l_shown; i++)
        n += snprintf(r[3] + n, 128 - n, "%s%.*s", i ? " " : "", shown[i].len, shown[i].s);
    snprintf(r[4], 128, "%s", note);
}

int prec_booster;

#define fail(s1, s2) {fprintf(stderr, "[Error %s] %s\n", s1, s2); return 0;}

pat_t* match(const char *s, pat_t *p, str_tok_t * t, const char **e)
{
    int i, n;

    while (*s == ' ') s++;
    *e = s;

    if (!*s) return &pat_eos;

    for (i = 0; p[i].str; i++) {
        if (p[i].lit)
            n = strncmp(s, p[i].lit, strlen(p[i].lit)) ? -1 : (int)strlen(p[i].lit);
        else
            n = p[i].fn(s);
        if (n < 0)
            continue;
        t->s = s;
        *e = s + (t->len = n);
        return p + i;
    }
    return 0;
}

int parse(const char *s) {
    pat_t *p;
    str_tok_t *t, tok;
    const char *v, *note;
    int vlen;

    prec_booster = l_queue = l_stack = l_shown = 0;
    while (*s) {
        p = match(s, pat_arg, &tok, &s);
        if (!p || p == &pat_eos) fail("parse arg", s);

        /* Odd logic here. Don't actually stack the parens: don't need to. */
        if (p->prec == -1) {
            prec_booster += 100;
            shown[l_shown++] = tok;
            row(tok.s, tok.len, "Push op token to stack", "");
            continue;
        }
        qpush(tok);
        row(tok.s, tok.len, "Add number to output", "");

re_op:      p = match(s, pat_ops, &tok, &s);
        if (!p) fail("parse op", s);

        tok.assoc = p->assoc;
        tok.prec = p->prec;

        if (p->prec > 0)
            tok.prec = p->prec + prec_booster;
        else if (p->prec == -1) {
            if (prec_booster < 100)
                fail("unmatched )", s);
            tok.prec = prec_booster;
        }

        /* the end of the text drains the stack; any other operator has no token text when it is the end */
        v = tok.s; vlen = tok.len;
        note = "Pop ops from stack to output";
        if (p == &pat_eos) {
            v = ""; vlen = 0;
            note = "Drain stack to output";
        }

        while (l_stack) {
            t = stack + l_stack - 1;
            if (!(t->prec == tok.prec && t->assoc == A_L)
                    && t->prec <= tok.prec)
                break;
            qpush(spop());
            row(v, vlen, "(Pop op)", note);
            v = ""; vlen = 0; note = "";
        }

        if (p->prec == -1) {
            prec_booster -= 100;
            l_shown--;  /* the "(" leaves the shown stack */
            row(v, vlen, "(Pop & discard \"(\")", note);
            row(v, vlen, "Discard \")\"", "");
            goto re_op;
        }

        if (!p->prec) {
            if (prec_booster)
                fail("unmatched (", s);
            return 1;
        }

        spush(tok);
        row(v, vlen, "Push op token to stack", "");
    }

    if (p->prec > 0)
        fail("unexpected eol", s);

    return 1;
}

int main()
{
    int i, j, w[5] = {0};
    const char *test = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";    /* RC mandated: OK */

    printf("For infix expression: '%s'\n\n", test);
    if (!parse(test)) return 1;
    for (i = 0; i < n_rows; i++)
        for (j = 0; j < 5; j++)
            if ((int)strlen(table[i][j]) > w[j]) w[j] = (int)strlen(table[i][j]);
    for (j = 0; j < 5; j++) {
        int pad = w[j] - (int)strlen(table[0][j]);
        printf("%s%*s%s%*s", j ? " " : "", pad / 2, "", table[0][j], pad - pad / 2, "");
    }
    printf("\n");
    for (i = 1; i < n_rows; i++) {
        for (j = 0; j < 5; j++)
            printf("%s%-*s", j ? " " : "", w[j], table[i][j]);
        printf("\n");
    }
    printf("\n The final output RPN is: '%s'\n", table[n_rows - 1][2]);

    return 0;
}
