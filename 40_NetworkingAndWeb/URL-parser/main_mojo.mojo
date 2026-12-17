# Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Splits the URL by hand the way Python's urlsplit does, because Mojo has no URL parser in its standard library.


def is_scheme_char(c: Int, first: Bool) -> Bool:
    var alpha = (c >= 65 and c <= 90) or (c >= 97 and c <= 122)
    if first:
        return alpha
    var digit = c >= 48 and c <= 57
    return alpha or digit or c == 43 or c == 45 or c == 46


def index_of(s: String, ch: String, start: Int = 0) -> Int:
    var b = s.as_bytes()
    var target = Int(ch.as_bytes()[0])
    for i in range(start, len(b)):
        if Int(b[i]) == target:
            return i
    return -1


def last_index_of(s: String, ch: String) -> Int:
    var b = s.as_bytes()
    var target = Int(ch.as_bytes()[0])
    for i in range(len(b) - 1, -1, -1):
        if Int(b[i]) == target:
            return i
    return -1


def sub(s: String, start: Int, end: Int) -> String:
    var b = s.as_bytes()
    var out = String()
    for i in range(start, end):
        out += chr(Int(b[i]))
    return out


def all_digits(s: String) -> Bool:
    var b = s.as_bytes()
    if len(b) == 0:
        return False
    for i in range(len(b)):
        var c = Int(b[i])
        if c < 48 or c > 57:
            return False
    return True


def main() raises:
    var urls = [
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
    for u in urls:
        var url = String(u)
        var rest = url
        var scheme = String()
        var colon = index_of(rest, ":")
        if colon > 0:
            var ok = True
            var rb = rest.as_bytes()
            for i in range(colon):
                if not is_scheme_char(Int(rb[i]), i == 0):
                    ok = False
            if ok:
                scheme = sub(rest, 0, colon).lower()
                rest = sub(rest, colon + 1, len(rest.as_bytes()))

        var netloc = String()
        if rest.startswith("//"):
            var n = len(rest.as_bytes())
            var end = n
            for ch in ["/", "?", "#"]:
                var p = index_of(rest, String(ch), 2)
                if p >= 0 and p < end:
                    end = p
            netloc = sub(rest, 2, end)
            rest = sub(rest, end, n)

        var fragment = String()
        var h = index_of(rest, "#")
        if h >= 0:
            fragment = sub(rest, h + 1, len(rest.as_bytes()))
            rest = sub(rest, 0, h)
        var query = String()
        var q = index_of(rest, "?")
        if q >= 0:
            query = sub(rest, q + 1, len(rest.as_bytes()))
            rest = sub(rest, 0, q)
        var path = rest

        var username = String()
        var password = String()
        var has_user = False
        var has_pass = False
        var hostport = netloc
        var at = last_index_of(netloc, "@")
        if at >= 0:
            var userinfo = sub(netloc, 0, at)
            hostport = sub(netloc, at + 1, len(netloc.as_bytes()))
            has_user = True
            var c = index_of(userinfo, ":")
            if c >= 0:
                username = sub(userinfo, 0, c)
                password = sub(userinfo, c + 1, len(userinfo.as_bytes()))
                has_pass = True
            else:
                username = userinfo

        var host = hostport
        var port = String()
        var has_port = False
        var pc = last_index_of(hostport, ":")
        var rb = last_index_of(hostport, "]")
        if pc >= 0 and pc > rb:
            var ps = sub(hostport, pc + 1, len(hostport.as_bytes()))
            if all_digits(ps):
                port = String(atol(ps))
                has_port = True
            host = sub(hostport, 0, pc)

        print("Parsing", url)
        print("scheme:", scheme)
        if has_user:
            print("username:", username)
        if has_pass:
            print("password:", password)
        if len(host.as_bytes()) > 0:
            print("host:", host)
        if has_port:
            print("port:", port)
        if len(path.as_bytes()) > 0:
            print("path:", path)
        if len(query.as_bytes()) > 0:
            print("query:", query)
        if len(fragment.as_bytes()) > 0:
            print("fragment:", fragment)
        print()
