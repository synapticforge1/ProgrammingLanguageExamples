// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution); main_ts.ts uses the URL class, which AssemblyScript lacks. No network or data file is involved. Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax: scheme, authority, path, query, fragment (Appendix B), then [userinfo@]host[:port].
// No normalization, no percent-decoding.
function parse(url: string): void {
  let rest = url;
  let scheme = "", auth = "", query = "", frag = "";
  let hasScheme = false, hasAuth = false;

  let i = rest.indexOf("#");
  if (i >= 0) { frag = rest.substring(i + 1); rest = rest.substring(0, i); }
  i = rest.indexOf("?");
  if (i >= 0) { query = rest.substring(i + 1); rest = rest.substring(0, i); }
  i = rest.indexOf(":");
  if (i > 0 && rest.substring(0, i).indexOf("/") < 0) { scheme = rest.substring(0, i); hasScheme = true; rest = rest.substring(i + 1); }
  if (rest.startsWith("//")) {
    rest = rest.substring(2);
    let j = rest.indexOf("/");
    if (j < 0) j = rest.length;
    auth = rest.substring(0, j);
    hasAuth = true;
    rest = rest.substring(j);
  }

  console.log("Parsing " + url);
  if (hasScheme) console.log("scheme: " + scheme);
  if (hasAuth) {
    let hostport = auth;
    const at = auth.lastIndexOf("@");
    if (at >= 0) {
      const userinfo = auth.substring(0, at);
      hostport = auth.substring(at + 1);
      const c = userinfo.indexOf(":");
      if (c >= 0) {
        console.log("username: " + userinfo.substring(0, c));
        console.log("password: " + userinfo.substring(c + 1));
      } else {
        console.log("username: " + userinfo);
      }
    }
    let host = hostport, port = "";
    const rb = hostport.indexOf("]");
    const colon = hostport.lastIndexOf(":");
    if (colon > rb) { host = hostport.substring(0, colon); port = hostport.substring(colon + 1); }
    if (host.length > 0) console.log("host: " + host);
    if (port.length > 0) console.log("port: " + port);
  }
  if (rest.length > 0) console.log("path: " + rest);
  if (query.length > 0) console.log("query: " + query);
  if (frag.length > 0) console.log("fragment: " + frag);
  console.log("");
}

const urls: string[] = [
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
for (let k = 0; k < urls.length; k++) parse(urls[k]);
