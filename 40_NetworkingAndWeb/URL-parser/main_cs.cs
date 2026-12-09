// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding, so System.Uri is not used.
string[] urls = [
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

foreach (var url in urls) Parse(url);

static void Parse(string url)
{
    string rest = url;
    string? scheme = null, authority = null, query = null, fragment = null;

    int i = rest.IndexOf('#');
    if (i >= 0) { fragment = rest[(i + 1)..]; rest = rest[..i]; }
    i = rest.IndexOf('?');
    if (i >= 0) { query = rest[(i + 1)..]; rest = rest[..i]; }
    i = rest.IndexOf(':');
    if (i > 0 && !rest[..i].Contains('/')) { scheme = rest[..i]; rest = rest[(i + 1)..]; }
    if (rest.StartsWith("//"))
    {
        rest = rest[2..];
        int j = rest.IndexOf('/');
        if (j < 0) j = rest.Length;
        authority = rest[..j];
        rest = rest[j..];
    }

    Console.WriteLine($"Parsing {url}");
    if (scheme != null) Console.WriteLine($"scheme: {scheme}");
    if (authority != null)
    {
        string hostport = authority;
        int at = authority.LastIndexOf('@');
        if (at >= 0)
        {
            string userinfo = authority[..at];
            hostport = authority[(at + 1)..];
            int c = userinfo.IndexOf(':');
            if (c >= 0)
            {
                Console.WriteLine($"username: {userinfo[..c]}");
                Console.WriteLine($"password: {userinfo[(c + 1)..]}");
            }
            else Console.WriteLine($"username: {userinfo}");
        }
        string host = hostport, port = "";
        int rb = hostport.IndexOf(']');
        int colon = hostport.LastIndexOf(':');
        if (colon > rb) { host = hostport[..colon]; port = hostport[(colon + 1)..]; }
        if (host.Length > 0) Console.WriteLine($"host: {host}");
        if (port.Length > 0) Console.WriteLine($"port: {port}");
    }
    if (rest.Length > 0) Console.WriteLine($"path: {rest}");
    if (!string.IsNullOrEmpty(query)) Console.WriteLine($"query: {query}");
    if (!string.IsNullOrEmpty(fragment)) Console.WriteLine($"fragment: {fragment}");
    Console.WriteLine();
}
