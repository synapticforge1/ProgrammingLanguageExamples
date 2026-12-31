// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Existing C version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D59): reads rsc/input.txt when no file is given.
// Changed: the file was a skeleton whose functions were empty placeholders (it printed nothing). The same
// functions are now filled in, following main_py.py's token rules; Token, the TOKEN_* names and the function
// names are kept, and the constants and macros tables are passed as one Env instead of two char**.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_INCLUDE_DEPTH 5

#define TOKEN_INCLUDE "INCLUDE"
#define TOKEN_CONSTANT "CONSTANT"
#define TOKEN_MACRO "MACRO"
#define TOKEN_CALL "CALL"
#define TOKEN_STRING "STRING"
#define TOKEN_COMMENT "COMMENT"
#define TOKEN_LITERAL "LITERAL"
#define TOKEN_ILLEGAL "ILLEGAL"

typedef struct {
    char *kind;
    char *name;
    char *params;
    char *expr;
    int start;
    int end;
} Token;

typedef struct {
    char *source;
    char *filename;
    Token token;
} PreprocessorError;

typedef struct {
    char *name;
    char *expr;
    int n_args;
} Entry;

typedef struct {
    Entry *constants;
    int n_constants;
    Entry *macros;
    int n_macros;
} Env;

static char *dup_n(const char *s, int n) {
    char *r = malloc(n + 1);
    memcpy(r, s, n);
    r[n] = 0;
    return r;
}

void throw_error(const char *message, const char *source, const char *filename, Token token) {
    int line = 1;
    for (int i = 0; i < token.start; i++) if (source[i] == '\n') line++;
    fprintf(stderr, "%s (%s:%d)\n", message, filename, line);
    exit(EXIT_FAILURE);
}

static int is_word(int c) { return isalnum(c) || c == '_'; }
static int is_ident_start(int c) { return isalpha(c) || c == '_'; }

// Length of an identifier at s, or 0.
static int ident_len(const char *s) {
    if (!is_ident_start((unsigned char)s[0])) return 0;
    int n = 1;
    while (is_word((unsigned char)s[n])) n++;
    return n;
}

static Token make_token(const char *kind, const char *name, const char *params, const char *expr, int start, int end) {
    Token t = { (char *)kind, (char *)name, (char *)params, (char *)expr, start, end };
    return t;
}

// #include "file" at the start of a line; returns the match length or 0.
static int match_include(const char *s, char **filename) {
    if (strncmp(s, "#include", 8) != 0) return 0;
    int i = 8, n;
    if (s[i] != ' ' && s[i] != '\t') return 0;
    while (s[i] == ' ' || s[i] == '\t') i++;
    if (s[i] != '"') return 0;
    i++;
    if (!is_ident_start((unsigned char)s[i])) return 0;
    int b = i;
    while (is_word((unsigned char)s[i]) || s[i] == '.' || s[i] == '/') i++;
    n = i - b;
    if (s[i] != '"') return 0;
    *filename = dup_n(s + b, n);
    i++;
    while (s[i] == ' ' || s[i] == '\t') i++;
    return (s[i] == '\n' || s[i] == 0) ? i : 0;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR at the start of a line; returns the match length or 0.
static int match_define(const char *s, char **name, char **params, char **expr, int *is_macro) {
    if (strncmp(s, "#define", 7) != 0) return 0;
    int i = 7;
    if (s[i] != ' ' && s[i] != '\t') return 0;
    while (s[i] == ' ' || s[i] == '\t') i++;
    int n = ident_len(s + i);
    if (!n) return 0;
    int b = i;
    i += n;
    int pb = -1, pe = -1;
    if (s[i] == '(') {
        pb = ++i;
        while (is_word((unsigned char)s[i]) || s[i] == '.' || s[i] == ',' || s[i] == ' ' || s[i] == '\t') i++;
        if (s[i] != ')') return 0;
        pe = i++;
    }
    if (s[i] != ' ') return 0;
    while (s[i] == ' ') i++;
    int eb = i;
    while (s[i] && s[i] != '\n') i++;
    *name = dup_n(s + b, n);
    *params = pb >= 0 ? dup_n(s + pb, pe - pb) : (char *)"";
    *expr = dup_n(s + eb, i - eb);
    *is_macro = pb >= 0;
    return i;
}

// #name(params)# anywhere; returns the match length or 0.
static int match_call(const char *s, char **name, char **params) {
    if (s[0] != '#') return 0;
    int n = ident_len(s + 1);
    if (!n || s[1 + n] != '(') return 0;
    int i = 2 + n, b = i;
    while (is_word((unsigned char)s[i]) || s[i] == '.' || s[i] == ',' || s[i] == ' ' || s[i] == '\t') i++;
    if (s[i] != ')' || s[i + 1] != '#') return 0;
    *name = dup_n(s + 1, n);
    *params = dup_n(s + b, i - b);
    return i + 2;
}

// Returns the tokens, ending with one whose kind is NULL.
Token *tokenize(const char *source, const char *filename) {
    int cap = 16, n = 0, p = 0, len = (int)strlen(source);
    Token *out = malloc(cap * sizeof(Token));
    (void)filename;
    while (p < len) {
        char *a = NULL, *b = NULL, *c = NULL;
        int is_macro = 0, m = 0;
        Token t;
        int at_bol = (p == 0 || source[p - 1] == '\n');
        if (at_bol && (m = match_include(source + p, &a))) {
            t = make_token(TOKEN_INCLUDE, "", "", a, p, p + m);
        } else if (at_bol && (m = match_define(source + p, &a, &b, &c, &is_macro))) {
            t = make_token(is_macro ? TOKEN_MACRO : TOKEN_CONSTANT, a, b, c, p, p + m);
        } else if ((m = match_call(source + p, &a, &b))) {
            t = make_token(TOKEN_CALL, a, b, "", p, p + m);
        } else {
            int e = p + 1;  // an illegal '#' or a run of text without '#'
            if (source[p] != '#') while (e < len && source[e] != '#') e++;
            m = e - p;
            t = make_token(TOKEN_LITERAL, "", "", dup_n(source + p, m), p, e);
        }
        if (n + 2 > cap) { cap *= 2; out = realloc(out, cap * sizeof(Token)); }
        out[n++] = t;
        p += m;
    }
    out[n] = make_token(NULL, "", "", "", len, len);
    return out;
}

static char *read_file(const char *name) {
    FILE *f = fopen(name, "rb");
    if (!f) { fprintf(stderr, "cannot open %s\n", name); exit(EXIT_FAILURE); }
    size_t cap = 4096, n = 0, r;
    char *buf = malloc(cap + 1);
    while ((r = fread(buf + n, 1, cap - n, f)) > 0) {
        n += r;
        if (n == cap) { cap *= 2; buf = realloc(buf, cap + 1); }
    }
    buf[n] = 0;
    fclose(f);
    return buf;
}

static Entry *find_entry(Entry *list, int n, const char *name) {
    for (int i = 0; i < n; i++) if (strcmp(list[i].name, name) == 0) return &list[i];
    return NULL;
}

// Splits on commas and trims each piece; always returns at least one piece.
char **parse_parameters(const char *params, int *count) {
    int n = 1;
    for (const char *p = params; *p; p++) if (*p == ',') n++;
    char **out = malloc(n * sizeof(char *));
    int k = 0;
    const char *p = params;
    for (;;) {
        const char *q = p;
        while (*q && *q != ',') q++;
        const char *a = p, *b = q;
        while (a < b && (*a == ' ' || *a == '\t')) a++;
        while (b > a && (b[-1] == ' ' || b[-1] == '\t')) b--;
        out[k++] = dup_n(a, (int)(b - a));
        if (!*q) break;
        p = q + 1;
    }
    *count = k;
    return out;
}

// Replaces each parameter name in expr by {index}.
char *parse_expression(char **params, int n_params, const char *expr) {
    size_t cap = strlen(expr) * 4 + 16, len = 0;
    char *out = malloc(cap);
    for (const char *p = expr; *p;) {
        if (is_word((unsigned char)*p)) {
            const char *q = p;
            while (is_word((unsigned char)*q)) q++;
            int w = (int)(q - p), hit = -1;
            for (int i = 0; i < n_params; i++)
                if ((int)strlen(params[i]) == w && strncmp(params[i], p, w) == 0) hit = i;
            if (hit >= 0) len += sprintf(out + len, "{%d}", hit);
            else { memcpy(out + len, p, w); len += w; }
            p = q;
        } else {
            out[len++] = *p++;
        }
        if (len + 32 > cap) { cap *= 2; out = realloc(out, cap); }
    }
    out[len] = 0;
    return out;
}

// Replaces every whole word that names a constant by its text.
char *substitute_constants(Env *env, const char *expr) {
    size_t cap = 256, len = 0;
    char *out = malloc(cap);
    for (const char *p = expr; *p;) {
        const char *q = p;
        const char *rep = NULL;
        size_t rl = 1;
        if (is_word((unsigned char)*p)) {
            while (is_word((unsigned char)*q)) q++;
            char *w = dup_n(p, (int)(q - p));
            Entry *e = find_entry(env->constants, env->n_constants, w);
            free(w);
            if (e) { rep = e->expr; rl = strlen(rep); } else { rep = p; rl = (size_t)(q - p); }
        } else {
            q = p + 1;
            rep = p;
        }
        while (len + rl + 1 > cap) { cap *= 2; out = realloc(out, cap); }
        memcpy(out + len, rep, rl);
        len += rl;
        p = q;
    }
    out[len] = 0;
    return out;
}

// Fills {index} markers in a macro body with the call's arguments.
static char *format_args(const char *tmpl, char **args, int n_args) {
    size_t cap = strlen(tmpl) + 64, len = 0;
    char *out = malloc(cap);
    for (const char *p = tmpl; *p;) {
        const char *rep = p;
        size_t rl = 1;
        int adv = 1;
        if (*p == '{' && isdigit((unsigned char)p[1])) {
            int k = atoi(p + 1), d = 1;
            while (isdigit((unsigned char)p[1 + d])) d++;
            if (p[1 + d] == '}' && k < n_args) { rep = args[k]; rl = strlen(rep); adv = d + 2; }
        }
        while (len + rl + 1 > cap) { cap *= 2; out = realloc(out, cap); }
        memcpy(out + len, rep, rl);
        len += rl;
        p += adv;
    }
    out[len] = 0;
    return out;
}

static char *_lstrip_one(const char *s) {
    if (s && s[0] == '\n') {
        return strdup(s + 1);
    }
    return strdup(s);
}

void preprocess(const char *source, const char *filename, FILE *stream, int debug, Env *env, int include_depth) {
    Token *tokens = tokenize(source, filename);
    int left_strip = 0;
    for (Token *t = tokens; t->kind; t++) {
        if (t->kind == TOKEN_LITERAL) {
            if (left_strip) {
                char *s = _lstrip_one(t->expr);
                fputs(s, stream);
                free(s);
                left_strip = 0;
            } else {
                fputs(t->expr, stream);
            }
        } else if (t->kind == TOKEN_CONSTANT) {
            if (debug) fprintf(stream, "/* Define %s as %s */\n", t->name, t->expr);
            if (find_entry(env->constants, env->n_constants, t->name)) {
                char msg[256];
                snprintf(msg, sizeof msg, "illegal constant redefinition '%s'", t->name);
                throw_error(msg, source, filename, *t);
            }
            env->constants = realloc(env->constants, (env->n_constants + 1) * sizeof(Entry));
            Entry e = { t->name, t->expr, 0 };
            env->constants[env->n_constants++] = e;
            left_strip = 1;
        } else if (t->kind == TOKEN_INCLUDE) {
            if (include_depth + 1 > MAX_INCLUDE_DEPTH) throw_error("maximum include depth reached", source, filename, *t);
            if (debug) fprintf(stream, "/* Include %s */\n", t->expr);
            char *inc = read_file(t->expr);
            preprocess(inc, filename, stream, debug, env, include_depth + 1);
            if (debug) fprintf(stream, "/* End %s */\n", t->expr);
            left_strip = 1;
        } else if (t->kind == TOKEN_MACRO) {
            if (debug) fprintf(stream, "/* Define %s(%s) as %s */\n", t->name, t->params, t->expr);
            if (find_entry(env->macros, env->n_macros, t->name)) {
                char msg[256];
                snprintf(msg, sizeof msg, "illegal macro redefinition '%s'", t->name);
                throw_error(msg, source, filename, *t);
            }
            int n;
            char **params = parse_parameters(t->params, &n);
            env->macros = realloc(env->macros, (env->n_macros + 1) * sizeof(Entry));
            Entry e = { t->name, parse_expression(params, n, t->expr), n };
            env->macros[env->n_macros++] = e;
            left_strip = 1;
        } else if (t->kind == TOKEN_CALL) {
            int n;
            char **args = parse_parameters(t->params, &n);
            Entry *m = find_entry(env->macros, env->n_macros, t->name);
            if (debug) {
                if (n > 0 && args[0][0]) {
                    fprintf(stream, "/* Use %s", t->name);
                    for (int i = 0; i < n; i++) fprintf(stream, "%s%s", i == n - 1 ? " and " : ", ", args[i]);
                    fputs(" */ ", stream);
                } else {
                    fprintf(stream, "/* Use %s */ ", t->name);
                }
            }
            if (!m || n != m->n_args) {
                fwrite(source + t->start, 1, t->end - t->start, stream);
            } else {
                char *body = format_args(m->expr, args, n);
                char *res = substitute_constants(env, body);
                fputs(res, stream);
                free(body);
                free(res);
            }
            left_strip = 0;
        } else {
            throw_error("unknown token kind", source, filename, *t);
        }
    }
}

int main(int argc, char *argv[]) {
    const char *infile = "rsc/input.txt";
    FILE *outfile = stdout;
    int debug = 0;

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-d") == 0 || strcmp(argv[i], "--debug") == 0) debug = 1;
        else infile = argv[i];
    }

    char *source = read_file(infile);
    Env env = { NULL, 0, NULL, 0 };
    preprocess(source, infile, outfile, debug, &env, 0);
    return 0;
}
