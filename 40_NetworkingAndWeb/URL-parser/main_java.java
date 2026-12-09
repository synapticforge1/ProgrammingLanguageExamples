// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
public class Main {
    // RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
    // No normalization and no percent-decoding.
    static void parse(String url) {
        String rest = url;
        String scheme = null, authority = null, query = null, fragment = null;

        int i = rest.indexOf('#');
        if (i >= 0) { fragment = rest.substring(i + 1); rest = rest.substring(0, i); }
        i = rest.indexOf('?');
        if (i >= 0) { query = rest.substring(i + 1); rest = rest.substring(0, i); }
        i = rest.indexOf(':');
        if (i > 0 && rest.substring(0, i).indexOf('/') < 0) { scheme = rest.substring(0, i); rest = rest.substring(i + 1); }
        if (rest.startsWith("//")) {
            rest = rest.substring(2);
            int j = rest.indexOf('/');
            if (j < 0) j = rest.length();
            authority = rest.substring(0, j);
            rest = rest.substring(j);
        }

        System.out.println("Parsing " + url);
        if (scheme != null) System.out.println("scheme: " + scheme);
        if (authority != null) {
            String hostport = authority;
            int at = authority.lastIndexOf('@');
            if (at >= 0) {
                String userinfo = authority.substring(0, at);
                hostport = authority.substring(at + 1);
                int colon = userinfo.indexOf(':');
                if (colon >= 0) {
                    System.out.println("username: " + userinfo.substring(0, colon));
                    System.out.println("password: " + userinfo.substring(colon + 1));
                } else {
                    System.out.println("username: " + userinfo);
                }
            }
            String host = hostport, port = "";
            int rb = hostport.indexOf(']');
            int colon = hostport.lastIndexOf(':');
            if (colon > rb) { host = hostport.substring(0, colon); port = hostport.substring(colon + 1); }
            if (!host.isEmpty()) System.out.println("host: " + host);
            if (!port.isEmpty()) System.out.println("port: " + port);
        }
        if (!rest.isEmpty()) System.out.println("path: " + rest);
        if (query != null && !query.isEmpty()) System.out.println("query: " + query);
        if (fragment != null && !fragment.isEmpty()) System.out.println("fragment: " + fragment);
        System.out.println();
    }

    public static void main(String[] args) {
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
        for (String url : urls) parse(url);
    }
}
