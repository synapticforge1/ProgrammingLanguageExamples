// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

// RFC 3986 generic syntax: scheme, authority, path, query, fragment (Appendix B), then [userinfo@]host[:port].
// No normalization, no percent-decoding.
fn int find_first(String s, char c)
{
    foreach (i, ch : s) if (ch == c) return (int)i;
    return -1;
}

fn int find_last(String s, char c)
{
    int r = -1;
    foreach (i, ch : s) if (ch == c) r = (int)i;
    return r;
}

fn void parse(String url)
{
    String rest = url;
    String scheme = "";
    String auth = "";
    String query = "";
    String frag = "";
    bool has_scheme = false;
    bool has_auth = false;
    bool has_query = false;
    bool has_frag = false;

    int i = find_first(rest, '#');
    if (i >= 0) { frag = rest[i + 1..]; has_frag = true; rest = rest[:i]; }
    i = find_first(rest, '?');
    if (i >= 0) { query = rest[i + 1..]; has_query = true; rest = rest[:i]; }
    i = find_first(rest, ':');
    if (i > 0 && find_first(rest[:i], '/') < 0) { scheme = rest[:i]; has_scheme = true; rest = rest[i + 1..]; }
    if (rest.len >= 2 && rest[0] == '/' && rest[1] == '/')
    {
        rest = rest[2..];
        int j = find_first(rest, '/');
        if (j < 0) j = (int)rest.len;
        auth = rest[:j];
        has_auth = true;
        rest = rest[j..];
    }

    io::printfn("Parsing %s", url);
    if (has_scheme) io::printfn("scheme: %s", scheme);
    if (has_auth)
    {
        String hostport = auth;
        int at = find_last(auth, '@');
        if (at >= 0)
        {
            String userinfo = auth[:at];
            hostport = auth[at + 1..];
            int c = find_first(userinfo, ':');
            if (c >= 0)
            {
                io::printfn("username: %s", userinfo[:c]);
                io::printfn("password: %s", userinfo[c + 1..]);
            }
            else
            {
                io::printfn("username: %s", userinfo);
            }
        }
        String host = hostport;
        String port = "";
        int rb = find_first(hostport, ']');
        int colon = find_last(hostport, ':');
        if (colon > rb) { host = hostport[:colon]; port = hostport[colon + 1..]; }
        if (host.len > 0) io::printfn("host: %s", host);
        if (port.len > 0) io::printfn("port: %s", port);
    }
    if (rest.len > 0) io::printfn("path: %s", rest);
    if (has_query && query.len > 0) io::printfn("query: %s", query);
    if (has_frag && frag.len > 0) io::printfn("fragment: %s", frag);
    io::printn("");
}

fn void main()
{
    String[] urls = {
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
    foreach (u : urls) parse(u);
}
