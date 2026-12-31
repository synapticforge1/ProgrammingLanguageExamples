// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Written for this collection from main_py.py (the Rosetta Code C solution needs the yajl library, which is not available, so a small parser and writer are hand-made). Task text: GFDL 1.3. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef enum { J_NULL, J_BOOL, J_INT, J_REAL, J_STRING, J_ARRAY, J_OBJECT } JType;

// One node type for every JSON value: an object keeps its keys and values in parallel arrays (order kept).
typedef struct Json {
    JType type;
    long long i;          // J_BOOL, J_INT
    double d;             // J_REAL
    char *s;              // J_STRING
    char **keys;          // J_OBJECT
    struct Json **items;  // J_ARRAY, J_OBJECT
    int n;
} Json;

static Json *new_node(JType type) {
    Json *j = calloc(1, sizeof(Json));
    j->type = type;
    return j;
}

static void add_item(Json *parent, const char *key, Json *item) {
    parent->items = realloc(parent->items, (parent->n + 1) * sizeof(Json *));
    if (parent->type == J_OBJECT) {
        parent->keys = realloc(parent->keys, (parent->n + 1) * sizeof(char *));
        parent->keys[parent->n] = strdup(key);
    }
    parent->items[parent->n++] = item;
}

static const char *p;

static void ws(void) {
    while (isspace((unsigned char)*p)) p++;
}

static char *parse_string(void) {
    char *out = malloc(strlen(p) + 1);
    int n = 0;
    p++; // opening quote
    while (*p != '"') {
        char c = *p++;
        if (c == '\\') {
            c = *p++;
            switch (c) {
                case 'n': c = '\n'; break;
                case 't': c = '\t'; break;
                case 'r': c = '\r'; break;
                case 'b': c = '\b'; break;
                case 'f': c = '\f'; break;
                default: break;
            }
        }
        out[n++] = c;
    }
    p++; // closing quote
    out[n] = 0;
    return out;
}

static Json *parse_value(void) {
    ws();
    if (*p == '{') {
        Json *obj = new_node(J_OBJECT);
        p++;
        ws();
        if (*p == '}') { p++; return obj; }
        for (;;) {
            ws();
            char *key = parse_string();
            ws();
            p++; // ':'
            add_item(obj, key, parse_value());
            free(key);
            ws();
            if (*p++ == '}') return obj;
        }
    } else if (*p == '[') {
        Json *arr = new_node(J_ARRAY);
        p++;
        ws();
        if (*p == ']') { p++; return arr; }
        for (;;) {
            add_item(arr, NULL, parse_value());
            ws();
            if (*p++ == ']') return arr;
        }
    } else if (*p == '"') {
        Json *str = new_node(J_STRING);
        str->s = parse_string();
        return str;
    } else if (strncmp(p, "true", 4) == 0) {
        Json *b = new_node(J_BOOL);
        b->i = 1;
        p += 4;
        return b;
    } else if (strncmp(p, "false", 5) == 0) {
        p += 5;
        return new_node(J_BOOL);
    } else if (strncmp(p, "null", 4) == 0) {
        p += 4;
        return new_node(J_NULL);
    }
    char *end;
    size_t len = strspn(p, "+-0123456789.eE");
    if (strcspn(p, ".eE") < len) {
        Json *r = new_node(J_REAL);
        r->d = strtod(p, &end);
        p = end;
        return r;
    }
    Json *num = new_node(J_INT);
    num->i = strtoll(p, &end, 10);
    p = end;
    return num;
}

static Json *parse_json(const char *text) {
    p = text;
    return parse_value();
}

static void put_string(const char *s) {
    putchar('"');
    for (; *s; s++) {
        switch (*s) {
            case '"': fputs("\\\"", stdout); break;
            case '\\': fputs("\\\\", stdout); break;
            case '\n': fputs("\\n", stdout); break;
            case '\t': fputs("\\t", stdout); break;
            case '\r': fputs("\\r", stdout); break;
            default: putchar(*s);
        }
    }
    putchar('"');
}

static void write_json(const Json *j) {
    switch (j->type) {
        case J_NULL: fputs("null", stdout); break;
        case J_BOOL: fputs(j->i ? "true" : "false", stdout); break;
        case J_INT: printf("%lld", j->i); break;
        case J_REAL: printf("%.14g", j->d); break;
        case J_STRING: put_string(j->s); break;
        case J_ARRAY:
            putchar('[');
            for (int k = 0; k < j->n; k++) {
                if (k) putchar(',');
                write_json(j->items[k]);
            }
            putchar(']');
            break;
        case J_OBJECT:
            putchar('{');
            for (int k = 0; k < j->n; k++) {
                if (k) putchar(',');
                put_string(j->keys[k]);
                putchar(':');
                write_json(j->items[k]);
            }
            putchar('}');
            break;
    }
}

static Json *get(const Json *obj, const char *key) {
    for (int k = 0; k < obj->n; k++)
        if (strcmp(obj->keys[k], key) == 0) return obj->items[k];
    return NULL;
}

static Json *make_int(long long v) {
    Json *j = new_node(J_INT);
    j->i = v;
    return j;
}

int main(void) {
    // Build a new data structure and serialize it.
    Json *sample = new_node(J_OBJECT);
    Json *blue = new_node(J_ARRAY);
    add_item(blue, NULL, make_int(1));
    add_item(blue, NULL, make_int(2));
    add_item(sample, "blue", blue);
    Json *ocean = new_node(J_STRING);
    ocean->s = strdup("water");
    add_item(sample, "ocean", ocean);
    write_json(sample);
    putchar('\n');

    // Load a JSON string into the data structure.
    Json *data = parse_json("{ \"foo\": 1, \"bar\": [10, \"apples\"] }");
    printf("foo = %lld\n", get(data, "foo")->i);
    fputs("bar = ", stdout);
    write_json(get(data, "bar"));
    putchar('\n');
    return 0;
}
