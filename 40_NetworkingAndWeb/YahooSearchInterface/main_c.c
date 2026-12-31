// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
// The markup is matched with plain string searches instead of a regex library.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_RESULTS 16
#define FIELD 512

typedef struct {
    char title[FIELD], content[FIELD], url[FIELD];
} YahooResult;

typedef struct {
    char query[64];
    int page;
    char url[256];  // the live URL this page would have been fetched from (not used, see above)
    char *content;
    YahooResult results[MAX_RESULTS];
    int nresults;
} YahooSearch;

// strip <...> tags and decode &amp;, like RC's fix()
static void fix(const char *s, size_t n, char *out) {
    size_t o = 0;
    for (size_t i = 0; i < n && o < FIELD - 1;) {
        if (s[i] == '<') {
            while (i < n && s[i] != '>') i++;
            i++;
        } else if (n - i >= 5 && strncmp(s + i, "&amp;", 5) == 0) {
            out[o++] = '&';
            i += 5;
        } else {
            out[o++] = s[i++];
        }
    }
    out[o] = 0;
}

static void search_open(YahooSearch *s, const char *query, int page) {
    snprintf(s->query, sizeof s->query, "%s", query);
    s->page = page;
    snprintf(s->url, sizeof s->url, "http://search.yahoo.com/search?p=%s&b=%d", query, (page - 1) * 10 + 1);
    char name[64];
    snprintf(name, sizeof name, "rsc/yahoo_results_p%d.html", page);
    FILE *f = fopen(name, "rb");
    if (!f) { perror(name); exit(1); }
    fseek(f, 0, SEEK_END);
    long len = ftell(f);
    fseek(f, 0, SEEK_SET);
    s->content = malloc(len + 1);
    s->content[fread(s->content, 1, len, f)] = 0;
    fclose(f);
    s->nresults = -1;
}

static void search_close(YahooSearch *s) { free(s->content); }

// <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
static int search_results(YahooSearch *s) {
    s->nresults = 0;
    const char *pos = s->content, *a, *b, *c;
    while (s->nresults < MAX_RESULTS && (a = strstr(pos, "<a class=\"yschttl spt\" href=\""))) {
        const char *t = strstr(a, "\">");
        if (!t) break;
        t += 2;
        b = strstr(t, "</a></h3></div>");
        if (!b) break;
        const char *sum = b + strlen("</a></h3></div>");
        c = strstr(sum, "</div>");
        if (!c) break;
        const char *u = strstr(c, "<span class=url>");
        if (!u) break;
        u += strlen("<span class=url>");
        const char *ue = strstr(u, "</span>");
        if (!ue) break;
        YahooResult *r = &s->results[s->nresults++];
        fix(t, b - t, r->title);
        fix(sum, c - sum, r->content);
        fix(u, ue - u, r->url);
        pos = ue;
    }
    return s->nresults;
}

static void search_next(YahooSearch *s, YahooSearch *next) { search_open(next, s->query, s->page + 1); }

static void show(YahooSearch *x) {
    printf("Page %d\n", x->page);
    int n = search_results(x);
    for (int i = 0; i < n; i++)
        printf("Title: %s\nSummary: %s\nURL: %s\n\n", x->results[i].title, x->results[i].content, x->results[i].url);
}

int main(void) {
    YahooSearch x, y;
    search_open(&x, "rosetta code", 1);
    show(&x);
    search_next(&x, &y);
    show(&y);
    search_close(&x);
    search_close(&y);
    return 0;
}
