# Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import urllib.parse as up # urlparse for Python v2

URLS = [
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

if __name__=="__main__":
    for u in URLS:
        # urlsplit (not urlparse) so that ';params' stays in the path
        url = up.urlsplit(u)
        # url.hostname lowercases and drops the [] of an IPv6 literal; take the host from netloc instead
        host = url.netloc.rpartition('@')[2]
        if url.port is not None:
            host = host[:-(len(str(url.port)) + 1)]

        print('Parsing', u)
        print('scheme:', url.scheme)
        if url.username is not None: print('username:', url.username)
        if url.password is not None: print('password:', url.password)
        if host: print('host:', host)
        if url.port is not None: print('port:', url.port)
        if url.path: print('path:', url.path)
        if url.query: print('query:', url.query)
        if url.fragment: print('fragment:', url.fragment)
        print()
