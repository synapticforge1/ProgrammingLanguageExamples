// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding, so Foundation's URL is not used.
func parse(_ url: String) {
    var rest = Substring(url)
    var scheme: Substring? = nil
    var authority: Substring? = nil
    var query: Substring? = nil
    var fragment: Substring? = nil

    if let i = rest.firstIndex(of: "#") { fragment = rest[rest.index(after: i)...]; rest = rest[..<i] }
    if let i = rest.firstIndex(of: "?") { query = rest[rest.index(after: i)...]; rest = rest[..<i] }
    if let i = rest.firstIndex(of: ":"), i > rest.startIndex, !rest[..<i].contains("/") {
        scheme = rest[..<i]
        rest = rest[rest.index(after: i)...]
    }
    if rest.hasPrefix("//") {
        rest = rest.dropFirst(2)
        let j = rest.firstIndex(of: "/") ?? rest.endIndex
        authority = rest[..<j]
        rest = rest[j...]
    }

    print("Parsing \(url)")
    if let scheme = scheme { print("scheme: \(scheme)") }
    if let authority = authority {
        var hostport = authority
        if let at = authority.lastIndex(of: "@") {
            let userinfo = authority[..<at]
            hostport = authority[authority.index(after: at)...]
            if let c = userinfo.firstIndex(of: ":") {
                print("username: \(userinfo[..<c])")
                print("password: \(userinfo[userinfo.index(after: c)...])")
            } else {
                print("username: \(userinfo)")
            }
        }
        var host = hostport
        var port: Substring = ""
        if let colon = hostport.lastIndex(of: ":") {
            let afterBracket = hostport.lastIndex(of: "]").map { colon > $0 } ?? true
            if afterBracket {
                host = hostport[..<colon]
                port = hostport[hostport.index(after: colon)...]
            }
        }
        if !host.isEmpty { print("host: \(host)") }
        if !port.isEmpty { print("port: \(port)") }
    }
    if !rest.isEmpty { print("path: \(rest)") }
    if let query = query, !query.isEmpty { print("query: \(query)") }
    if let fragment = fragment, !fragment.isEmpty { print("fragment: \(fragment)") }
    print("")
}

let urls = [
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
]
for url in urls { parse(url) }
