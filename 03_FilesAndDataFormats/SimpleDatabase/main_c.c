/* Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database */
/* Transliterated from main_py.py (Rosetta Code's C solution uses fixed book records and other commands, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md. */
/* Works on a copy of rsc/simdb.csv in work_c/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced. */
/* Changed (D99): rows, fields and the -f text grow as needed, and a command of more than 64 words is refused (fixed sizes overflowed). */
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup and usleep are hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/stat.h>
#ifdef _WIN32
#include <direct.h>
#include <windows.h>
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#define SLEEP20() Sleep(20)
#else
#include <unistd.h>
#define MKDIR(p) mkdir(p, 0755)
#define RMDIR(p) rmdir(p)
#define SLEEP20() usleep(20000)
#endif

#define WORK "work_c"
#define DB "work_c/simdb.csv"
#define MAXTOK 64

typedef struct { int n; char **f; } Row;

static void *need(void *p) { if (!p) { fprintf(stderr, "out of memory\n"); exit(1); } return p; }
typedef struct {
    const char *command;
    const char *desc, *tag, *date;
    const char *fk[MAXTOK], *fv[MAXTOK];
    int nf, interactive;
} Args;

/* ---- CSV (quotes, doubled quotes, commas) ---- */
static void add_field(Row *row, const char *text) {
    row->f = need(realloc(row->f, (row->n + 1) * sizeof *row->f));
    row->f[row->n++] = need(strdup(text));
}

/* the rows go in a new array at *rows */
static int parse_csv(const char *s, Row **rows) {
    int nrows = 0, rowcap = 0, any = 0, inq = 0;
    Row row = {0};
    size_t cap = strlen(s) + 1, len = 0;
    char *f = need(malloc(cap));
    for (size_t i = 0;; i++) {
        char c = s[i];
        int end = (c == 0);
        if (inq && !end) {
            if (c == '"') { if (s[i + 1] == '"') { f[len++] = '"'; i++; } else inq = 0; }
            else f[len++] = c;
            continue;
        }
        if (!end && c == '"') { inq = 1; any = 1; continue; }
        if (!end && c == ',') {
            f[len] = 0; add_field(&row, f); len = 0; any = 1; continue;
        }
        if (end || c == '\n' || c == '\r') {
            if (c == '\r' && s[i + 1] == '\n') i++;
            if (any || len > 0) {
                f[len] = 0; add_field(&row, f);
                if (nrows == rowcap) *rows = need(realloc(*rows, (rowcap += 256) * sizeof **rows));
                (*rows)[nrows++] = row;
            }
            memset(&row, 0, sizeof row); len = 0; any = 0;
            if (end) break;
            continue;
        }
        f[len++] = c; any = 1;
    }
    free(f);
    return nrows;
}

static void write_csv_line(FILE *out, char **f, int n) {
    for (int i = 0; i < n; i++) {
        if (i) fputc(',', out);
        if (strpbrk(f[i], ",\"\r\n")) {
            fputc('"', out);
            for (const char *p = f[i]; *p; p++) { if (*p == '"') fputc('"', out); fputc(*p, out); }
            fputc('"', out);
        } else fputs(f[i], out);
    }
    fputc('\n', out);
}

static char *read_file(const char *path) {
    FILE *fp = fopen(path, "rb");
    if (!fp) return NULL;
    fseek(fp, 0, SEEK_END);
    long n = ftell(fp);
    fseek(fp, 0, SEEK_SET);
    char *buf = need(malloc(n + 1));
    size_t got = fread(buf, 1, n, fp);
    buf[got] = 0;
    fclose(fp);
    return buf;
}

static Row *rows;
static int load_rows(void) {
    char *t = read_file(DB);
    if (!t) return 0;
    rows = NULL; /* the rows of an earlier command stay in use until the program ends */
    int n = parse_csv(t, &rows);
    free(t);
    return n;
}

static int db_exists(void) { FILE *f = fopen(DB, "rb"); if (f) fclose(f); return f != NULL; }

static const char *fld(Row *r, int i) { return i < r->n ? r->f[i] : ""; }

static void print_record(Row *r) {
    printf("\nDate: %s\nTag: %s\nDesc: %s\nFields: %s\n", fld(r, 3), fld(r, 1), fld(r, 0), fld(r, 2));
}

/* ---- commands ---- */
static void do_add(Args *a) {
    /* a Python dict: a repeated key keeps its first place and takes the last value */
    const char *keys[MAXTOK], *vals[MAXTOK];
    int n = 0;
    for (int i = 0; i < a->nf; i++) {
        int found = 0;
        for (int j = 0; j < n; j++) if (strcmp(keys[j], a->fk[i]) == 0) { vals[j] = a->fv[i]; found = 1; }
        if (!found) { keys[n] = a->fk[i]; vals[n] = a->fv[i]; n++; }
    }
    size_t size = 3;
    for (int i = 0; i < n; i++) size += strlen(keys[i]) + strlen(vals[i]) + 8;
    char *fields = need(malloc(size));
    strcpy(fields, "{");
    for (int i = 0; i < n; i++) {
        if (i) strcat(fields, ", ");
        strcat(fields, "'"); strcat(fields, keys[i]); strcat(fields, "': '"); strcat(fields, vals[i]); strcat(fields, "'");
    }
    strcat(fields, "}");
    FILE *out = fopen(DB, "ab");
    char *rec[4] = {(char *)a->desc, (char *)a->tag, fields, (char *)a->date};
    write_csv_line(out, rec, 4);
    fclose(out);
    free(fields);
    puts("Added record to simdb.csv");
}

static void do_remove(Args *a) {
    if (a->desc[0] == 0) { puts("Error: -d (description) is required to identify the record to remove."); return; }
    if (!db_exists()) { puts("Database not found."); return; }
    int n = load_rows();
    FILE *out = fopen(DB, "wb");
    for (int i = 0; i < n; i++) if (strcmp(rows[i].f[0], a->desc) != 0) write_csv_line(out, rows[i].f, rows[i].n);
    fclose(out);
    printf("Removed records matching \"%s\"\n", a->desc);
}

static void do_pl(void) {
    if (!db_exists()) { puts("Database empty or not found."); return; }
    int n = load_rows();
    if (n > 0) print_record(&rows[n - 1]); else puts("No records found.");
}

static void do_pt(Args *a) {
    if (a->tag[0] == 0) { puts("Error: -t (tag) is required for this command."); return; }
    if (!db_exists()) { puts("Database not found."); return; }
    int n = load_rows();
    for (int i = 0; i < n; i++) if (rows[i].n > 1 && strcmp(rows[i].f[1], a->tag) == 0) print_record(&rows[i]);
}

static void do_pa(void) {
    if (!db_exists()) { puts("Database not found."); return; }
    int n = load_rows(), m = 0;
    Row *recs = need(malloc((n + 1) * sizeof *recs));
    for (int i = 0; i < n; i++) if (rows[i].n >= 4) recs[m++] = rows[i];
    if (m == 0) { puts("No records to display."); free(recs); return; }
    /* stable insertion sort by date */
    for (int i = 1; i < m; i++) {
        Row key = recs[i];
        int j = i - 1;
        while (j >= 0 && strcmp(recs[j].f[3], key.f[3]) > 0) { recs[j + 1] = recs[j]; j--; }
        recs[j + 1] = key;
    }
    for (int i = 0; i < m; i++) print_record(&recs[i]);
    free(recs);
}

/* returns 0 when the session should end */
static int run_logic(Args *a) {
    char now[64];
    if (strcmp(a->command, "exit") == 0) { puts("Exiting..."); return 0; }
    if (strcmp(a->command, "add") == 0) {
        if (a->date[0] == 0) {
            time_t t = time(NULL);
            struct tm *u = gmtime(&t);
            strftime(now, sizeof now, "%Y-%m-%dT%H:%M:%S.000000+00:00", u);
            a->date = now;
        }
        do_add(a);
    } else if (strcmp(a->command, "remove") == 0) do_remove(a);
    else if (strcmp(a->command, "pl") == 0) do_pl();
    else if (strcmp(a->command, "pt") == 0) do_pt(a);
    else if (strcmp(a->command, "pa") == 0) do_pa();
    return 1;
}

static int parse_args(char **t, int n, Args *a) {
    int have = 0;
    memset(a, 0, sizeof *a);
    a->desc = a->tag = a->date = "";
    for (int i = 0; i < n; i++) {
        const char *s = t[i];
        if (!strcmp(s, "-d") || !strcmp(s, "--description")) { if (i + 1 >= n) return 0; a->desc = t[++i]; }
        else if (!strcmp(s, "-t") || !strcmp(s, "--tag")) { if (i + 1 >= n) return 0; a->tag = t[++i]; }
        else if (!strcmp(s, "-D") || !strcmp(s, "--date")) { if (i + 1 >= n) return 0; a->date = t[++i]; }
        else if (!strcmp(s, "-f") || !strcmp(s, "--field")) {
            if (i + 2 >= n || a->nf >= MAXTOK) return 0;
            a->fk[a->nf] = t[++i]; a->fv[a->nf] = t[++i]; a->nf++;
        } else if (!strcmp(s, "-i") || !strcmp(s, "--interactive")) a->interactive = 1;
        else if (!strcmp(s, "add") || !strcmp(s, "remove") || !strcmp(s, "pl") || !strcmp(s, "pt") || !strcmp(s, "pa") || !strcmp(s, "exit")) {
            if (have) return 0;
            a->command = s; have = 1;
        } else return 0;
    }
    if (!have) a->command = "pa";
    return 1;
}

/* shlex.split: whitespace, 'single' and "double" quotes; edits the line in place; -1 for more than MAXTOK words */
static int shlex_split(char *line, char **out) {
    int n = 0, in = 0;
    char q = 0, *w = line, *start = NULL;
    for (char *p = line;; p++) {
        char c = *p;
        if (q) { if (c == 0) break; if (c == q) q = 0; else *w++ = c; continue; }
        if (c == '\'' || c == '"') { if (!in) { start = w; in = 1; } q = c; continue; }
        if (c == ' ' || c == '\t' || c == 0) {
            if (in) { if (n == MAXTOK) return -1; *w++ = 0; out[n++] = start; in = 0; }
            if (c == 0) break;
            continue;
        }
        if (!in) { start = w; in = 1; }
        *w++ = c;
    }
    return n;
}

static void start_interactive(void) {
    char line[4096];
    puts("--- SimDB Interactive Mode (Type 'exit' to quit) ---");
    for (;;) {
        printf("\nsimdb> ");
        fflush(stdout);
        if (!fgets(line, sizeof line, stdin)) break;
        char *s = line;
        while (*s == ' ' || *s == '\t') s++;
        size_t l = strlen(s);
        while (l > 0 && (s[l - 1] == '\n' || s[l - 1] == '\r' || s[l - 1] == ' ' || s[l - 1] == '\t')) s[--l] = 0;
        if (l == 0) continue;
        char *tok[MAXTOK];
        int n = shlex_split(s, tok);
        Args a;
        if (n < 0 || !parse_args(tok, n, &a)) { fprintf(stderr, "simdb: invalid arguments\n"); continue; }
        if (!run_logic(&a)) break;
    }
}

static int dir_exists(const char *p) { struct stat st; return stat(p, &st) == 0; }

static void remove_work(void) {
    for (int i = 0; i < 50; i++) {
        remove(DB);
        RMDIR(WORK);
        if (!dir_exists(WORK)) return;
        SLEEP20();
    }
    remove(DB);
    if (RMDIR(WORK) != 0 && dir_exists(WORK)) { fprintf(stderr, "cannot remove " WORK "\n"); exit(1); }
}

int main(int argc, char **argv) {
    remove_work();
    MKDIR(WORK);
    char *data = read_file("rsc/simdb.csv");
    if (!data) { fprintf(stderr, "missing rsc/simdb.csv\n"); return 1; }
    FILE *out = fopen(DB, "wb");
    fputs(data, out);
    fclose(out);
    free(data);
    Args a;
    if (parse_args(argv + 1, argc - 1, &a)) {
        if (a.interactive) start_interactive(); else run_logic(&a);
    }
    remove_work();
    return 0;
}
