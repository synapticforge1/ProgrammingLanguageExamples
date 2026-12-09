// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <string_view>
#include <vector>
using namespace std;

// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding.
static void parse(string_view url) {
    string_view rest = url;
    bool has_scheme = false, has_auth = false, has_query = false, has_frag = false;
    string_view scheme, authority, query, fragment;

    size_t i = rest.find('#');
    if (i != string_view::npos) { has_frag = true; fragment = rest.substr(i + 1); rest = rest.substr(0, i); }
    i = rest.find('?');
    if (i != string_view::npos) { has_query = true; query = rest.substr(i + 1); rest = rest.substr(0, i); }
    i = rest.find(':');
    if (i != string_view::npos && i > 0 && rest.substr(0, i).find('/') == string_view::npos) {
        has_scheme = true; scheme = rest.substr(0, i); rest = rest.substr(i + 1);
    }
    if (rest.starts_with("//")) {
        rest.remove_prefix(2);
        size_t j = rest.find('/');
        if (j == string_view::npos) j = rest.size();
        has_auth = true; authority = rest.substr(0, j); rest = rest.substr(j);
    }

    cout << "Parsing " << url << "\n";
    if (has_scheme) cout << "scheme: " << scheme << "\n";
    if (has_auth) {
        string_view hostport = authority;
        size_t at = authority.rfind('@');
        if (at != string_view::npos) {
            string_view userinfo = authority.substr(0, at);
            hostport = authority.substr(at + 1);
            size_t colon = userinfo.find(':');
            if (colon != string_view::npos) {
                cout << "username: " << userinfo.substr(0, colon) << "\n";
                cout << "password: " << userinfo.substr(colon + 1) << "\n";
            } else {
                cout << "username: " << userinfo << "\n";
            }
        }
        string_view host = hostport, port;
        size_t rb = hostport.find(']');
        size_t colon = hostport.rfind(':');
        if (colon != string_view::npos && (rb == string_view::npos || colon > rb)) {
            host = hostport.substr(0, colon);
            port = hostport.substr(colon + 1);
        }
        if (!host.empty()) cout << "host: " << host << "\n";
        if (!port.empty()) cout << "port: " << port << "\n";
    }
    if (!rest.empty()) cout << "path: " << rest << "\n";
    if (has_query && !query.empty()) cout << "query: " << query << "\n";
    if (has_frag && !fragment.empty()) cout << "fragment: " << fragment << "\n";
    cout << "\n";
}

int main() {
    const vector<string_view> urls = {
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
        "http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64"
    };
    for (auto url : urls) parse(url);
}
