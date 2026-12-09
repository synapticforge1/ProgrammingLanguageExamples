// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding, so Dart's Uri class is not used.
void parse(String url) {
  var rest = url;
  String? scheme, authority, query, fragment;

  var i = rest.indexOf('#');
  if (i >= 0) { fragment = rest.substring(i + 1); rest = rest.substring(0, i); }
  i = rest.indexOf('?');
  if (i >= 0) { query = rest.substring(i + 1); rest = rest.substring(0, i); }
  i = rest.indexOf(':');
  if (i > 0 && !rest.substring(0, i).contains('/')) { scheme = rest.substring(0, i); rest = rest.substring(i + 1); }
  if (rest.startsWith('//')) {
    rest = rest.substring(2);
    var j = rest.indexOf('/');
    if (j < 0) j = rest.length;
    authority = rest.substring(0, j);
    rest = rest.substring(j);
  }

  print('Parsing $url');
  if (scheme != null) print('scheme: $scheme');
  if (authority != null) {
    var hostport = authority;
    final at = authority.lastIndexOf('@');
    if (at >= 0) {
      final userinfo = authority.substring(0, at);
      hostport = authority.substring(at + 1);
      final colon = userinfo.indexOf(':');
      if (colon >= 0) {
        print('username: ${userinfo.substring(0, colon)}');
        print('password: ${userinfo.substring(colon + 1)}');
      } else {
        print('username: $userinfo');
      }
    }
    var host = hostport, port = '';
    final rb = hostport.indexOf(']');
    final colon = hostport.lastIndexOf(':');
    if (colon > rb) { host = hostport.substring(0, colon); port = hostport.substring(colon + 1); }
    if (host.isNotEmpty) print('host: $host');
    if (port.isNotEmpty) print('port: $port');
  }
  if (rest.isNotEmpty) print('path: $rest');
  if (query != null && query.isNotEmpty) print('query: $query');
  if (fragment != null && fragment.isNotEmpty) print('fragment: $fragment');
  print('');
}

void main() {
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
    "http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64",
  ];
  for (final url in urls) {
    parse(url);
  }
}
