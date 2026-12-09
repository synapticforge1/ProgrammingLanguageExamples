# Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
# Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
# RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
# No normalization and no percent-decoding. (All test URLs are ASCII, so byte indexing is safe.)
function parse_url(url::String)
    rest = url
    scheme = nothing
    authority = nothing
    query = ""
    fragment = ""

    i = findfirst('#', rest)
    if i !== nothing
        fragment = rest[i+1:end]
        rest = rest[1:i-1]
    end
    i = findfirst('?', rest)
    if i !== nothing
        query = rest[i+1:end]
        rest = rest[1:i-1]
    end
    i = findfirst(':', rest)
    if i !== nothing && i > 1 && !occursin('/', rest[1:i-1])
        scheme = rest[1:i-1]
        rest = rest[i+1:end]
    end
    if startswith(rest, "//")
        rest = rest[3:end]
        j = findfirst('/', rest)
        j = j === nothing ? length(rest) + 1 : j
        authority = rest[1:j-1]
        rest = rest[j:end]
    end

    println("Parsing ", url)
    scheme !== nothing && println("scheme: ", scheme)
    if authority !== nothing
        hostport = authority
        at = findlast('@', authority)
        if at !== nothing
            userinfo = authority[1:at-1]
            hostport = authority[at+1:end]
            c = findfirst(':', userinfo)
            if c !== nothing
                println("username: ", userinfo[1:c-1])
                println("password: ", userinfo[c+1:end])
            else
                println("username: ", userinfo)
            end
        end
        host = hostport
        port = ""
        colon = findlast(':', hostport)
        if colon !== nothing
            rb = findlast(']', hostport)
            if rb === nothing || colon > rb
                host = hostport[1:colon-1]
                port = hostport[colon+1:end]
            end
        end
        isempty(host) || println("host: ", host)
        isempty(port) || println("port: ", port)
    end
    isempty(rest) || println("path: ", rest)
    isempty(query) || println("query: ", query)
    isempty(fragment) || println("fragment: ", fragment)
    println()
end

urls = [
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
for url in urls
    parse_url(url)
end
