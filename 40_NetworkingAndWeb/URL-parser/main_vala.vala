// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding, so GLib.Uri is not used.
void parse(string url) {
    string rest = url;
    string scheme = "";
    string authority = "";
    bool has_auth = false;
    string query = "";
    string fragment = "";

    int i = rest.index_of_char('#');
    if (i >= 0) { fragment = rest.substring(i + 1); rest = rest.substring(0, i); }
    i = rest.index_of_char('?');
    if (i >= 0) { query = rest.substring(i + 1); rest = rest.substring(0, i); }
    i = rest.index_of_char(':');
    if (i > 0 && !rest.substring(0, i).contains("/")) { scheme = rest.substring(0, i); rest = rest.substring(i + 1); }
    if (rest.has_prefix("//")) {
        rest = rest.substring(2);
        int j = rest.index_of_char('/');
        if (j < 0) j = rest.length;
        authority = rest.substring(0, j);
        has_auth = true;
        rest = rest.substring(j);
    }

    print("Parsing %s\n", url);
    if (scheme != "") print("scheme: %s\n", scheme);
    if (has_auth) {
        string hostport = authority;
        int at = authority.last_index_of_char('@');
        if (at >= 0) {
            string userinfo = authority.substring(0, at);
            hostport = authority.substring(at + 1);
            int c = userinfo.index_of_char(':');
            if (c >= 0) {
                print("username: %s\n", userinfo.substring(0, c));
                print("password: %s\n", userinfo.substring(c + 1));
            } else {
                print("username: %s\n", userinfo);
            }
        }
        string host = hostport;
        string port = "";
        int colon = hostport.last_index_of_char(':');
        int rb = hostport.last_index_of_char(']');
        if (colon >= 0 && colon > rb) {
            host = hostport.substring(0, colon);
            port = hostport.substring(colon + 1);
        }
        if (host != "") print("host: %s\n", host);
        if (port != "") print("port: %s\n", port);
    }
    if (rest != "") print("path: %s\n", rest);
    if (query != "") print("query: %s\n", query);
    if (fragment != "") print("fragment: %s\n", fragment);
    print("\n");
}

void main() {
    string[] urls = {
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
    foreach (string url in urls) {
        parse(url);
    }
}
