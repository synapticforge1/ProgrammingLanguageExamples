// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding, so the built-in URL class is not used.
function parse(url) {
    const out = [];
    let rest = url;
    let fragment = null, query = null, scheme = null, authority = null;

    let i = rest.indexOf('#');
    if (i >= 0) { fragment = rest.slice(i + 1); rest = rest.slice(0, i); }
    i = rest.indexOf('?');
    if (i >= 0) { query = rest.slice(i + 1); rest = rest.slice(0, i); }
    i = rest.indexOf(':');
    if (i > 0 && !rest.slice(0, i).includes('/')) { scheme = rest.slice(0, i); rest = rest.slice(i + 1); }
    if (rest.startsWith('//')) {
        rest = rest.slice(2);
        let j = rest.indexOf('/');
        if (j < 0) j = rest.length;
        authority = rest.slice(0, j);
        rest = rest.slice(j);
    }

    if (scheme !== null) out.push(`scheme: ${scheme}`);
    if (authority !== null) {
        let hostport = authority;
        const at = authority.lastIndexOf('@');
        if (at >= 0) {
            const userinfo = authority.slice(0, at);
            hostport = authority.slice(at + 1);
            const colon = userinfo.indexOf(':');
            if (colon >= 0) {
                out.push(`username: ${userinfo.slice(0, colon)}`);
                out.push(`password: ${userinfo.slice(colon + 1)}`);
            } else {
                out.push(`username: ${userinfo}`);
            }
        }
        let host = hostport, port = '';
        const rb = hostport.indexOf(']');
        const colon = hostport.lastIndexOf(':');
        if (colon > rb) { host = hostport.slice(0, colon); port = hostport.slice(colon + 1); }
        if (host) out.push(`host: ${host}`);
        if (port) out.push(`port: ${port}`);
    }
    if (rest) out.push(`path: ${rest}`);
    if (query) out.push(`query: ${query}`);
    if (fragment) out.push(`fragment: ${fragment}`);
    return out;
}

const urls = [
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
];

for (const url of urls) {
    console.log(`Parsing ${url}`);
    for (const line of parse(url)) console.log(line);
    console.log('');
}
