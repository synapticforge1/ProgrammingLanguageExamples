// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

// RFC 3986 generic syntax: split into scheme, authority, path, query, fragment (Appendix B),
// then authority into [userinfo@]host[:port]. No normalization, no percent-decoding.
static void print_part(const char *name, const char *s, size_t n) {
    printf("%s: %.*s\n", name, (int)n, s);
}

static void parse(const char *url) {
    const char *p = url, *end = url + strlen(url);
    const char *scheme = NULL, *auth = NULL, *query = NULL, *frag = NULL;
    size_t scheme_n = 0, auth_n = 0, query_n = 0, frag_n = 0;

    const char *h = memchr(p, '#', end - p);
    if (h) { frag = h + 1; frag_n = end - frag; end = h; }
    const char *q = memchr(p, '?', end - p);
    if (q) { query = q + 1; query_n = end - query; end = q; }
    const char *c = memchr(p, ':', end - p);
    if (c && c > p && !memchr(p, '/', c - p)) { scheme = p; scheme_n = c - p; p = c + 1; }
    if (end - p >= 2 && p[0] == '/' && p[1] == '/') {
        auth = p + 2;
        const char *s = memchr(auth, '/', end - auth);
        auth_n = (s ? s : end) - auth;
        p = auth + auth_n;
    }

    printf("Parsing %s\n", url);
    if (scheme) print_part("scheme", scheme, scheme_n);
    if (auth) {
        const char *a = auth, *ae = auth + auth_n;
        const char *at = NULL;
        for (const char *i = a; i < ae; i++) if (*i == '@') at = i;
        if (at) {
            const char *colon = memchr(a, ':', at - a);
            if (colon) {
                print_part("username", a, colon - a);
                print_part("password", colon + 1, at - colon - 1);
            } else {
                print_part("username", a, at - a);
            }
            a = at + 1;
        }
        const char *hp_end = ae;
        const char *port = NULL;
        if (a < ae && *a == '[') {
            const char *rb = memchr(a, ']', ae - a);
            if (rb) {
                hp_end = rb + 1;
                if (hp_end < ae && *hp_end == ':') port = hp_end + 1;
            }
        } else {
            const char *colon = NULL;
            for (const char *i = a; i < ae; i++) if (*i == ':') colon = i;
            if (colon) { hp_end = colon; port = colon + 1; }
        }
        if (hp_end > a) print_part("host", a, hp_end - a);
        if (port && port < ae) print_part("port", port, ae - port);
    }
    if (end > p) print_part("path", p, end - p);
    if (query && query_n) print_part("query", query, query_n);
    if (frag && frag_n) print_part("fragment", frag, frag_n);
    printf("\n");
}

int main(void) {
    const char *urls[] = {
        "foo://example.com:8042/over/there?name=ferret#nose",
        "urn:example:animal:ferret:nose",
        "jdbc:mysql://test_user:ouupppssss@localhost:3306/sakila?profileSQL=true",
        "ftp://ftp.is.co.za/rfc/rfc1808.txt",
        "http://www.ietf.org/rfc/rfc2396.txt#header1",
        "ldap://[2001:db8::7]/c=GB?objectClass=one&objectClass=two",
        "mailto:John.Doe@example.com",
        "news:comp.infosystems.www.servers.unix",
        "tel:+1-816-555-1212",
        "telnet://192.0.2.16:80/",
        "urn:oasis:names:specification:docbook:dtd:xml:4.1.2",
        "ssh://alice@example.com",
        "https://bob:pass@example.com/place",
        "http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64",
    };
    for (size_t i = 0; i < sizeof urls / sizeof *urls; i++) parse(urls[i]);
    return 0;
}
