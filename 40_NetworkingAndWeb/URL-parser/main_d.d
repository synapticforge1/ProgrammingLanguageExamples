// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.string : indexOf, lastIndexOf;

// RFC 3986 generic syntax: scheme, authority, path, query, fragment (Appendix B), then [userinfo@]host[:port].
// No normalization, no percent-decoding.
void parse(string url)
{
    string rest = url;
    string scheme, auth, query, frag;
    bool hasScheme, hasAuth, hasQuery, hasFrag;

    auto i = rest.indexOf('#');
    if (i >= 0) { frag = rest[i + 1 .. $]; hasFrag = true; rest = rest[0 .. i]; }
    i = rest.indexOf('?');
    if (i >= 0) { query = rest[i + 1 .. $]; hasQuery = true; rest = rest[0 .. i]; }
    i = rest.indexOf(':');
    if (i > 0 && rest[0 .. i].indexOf('/') < 0) { scheme = rest[0 .. i]; hasScheme = true; rest = rest[i + 1 .. $]; }
    if (rest.length >= 2 && rest[0] == '/' && rest[1] == '/')
    {
        rest = rest[2 .. $];
        auto j = rest.indexOf('/');
        if (j < 0) j = rest.length;
        auth = rest[0 .. j];
        hasAuth = true;
        rest = rest[j .. $];
    }

    writeln("Parsing ", url);
    if (hasScheme) writeln("scheme: ", scheme);
    if (hasAuth)
    {
        string hostport = auth;
        auto at = auth.lastIndexOf('@');
        if (at >= 0)
        {
            string userinfo = auth[0 .. at];
            hostport = auth[at + 1 .. $];
            auto c = userinfo.indexOf(':');
            if (c >= 0)
            {
                writeln("username: ", userinfo[0 .. c]);
                writeln("password: ", userinfo[c + 1 .. $]);
            }
            else
                writeln("username: ", userinfo);
        }
        string host = hostport, port = "";
        auto rb = hostport.indexOf(']');
        auto colon = hostport.lastIndexOf(':');
        if (colon > rb) { host = hostport[0 .. colon]; port = hostport[colon + 1 .. $]; }
        if (host.length > 0) writeln("host: ", host);
        if (port.length > 0) writeln("port: ", port);
    }
    if (rest.length > 0) writeln("path: ", rest);
    if (hasQuery && query.length > 0) writeln("query: ", query);
    if (hasFrag && frag.length > 0) writeln("fragment: ", frag);
    writeln();
}

void main()
{
    immutable string[] urls = [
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
    ];
    foreach (u; urls) parse(u);
}
