# Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
# Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
# RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
# No normalization and no percent-decoding, so Nushell's `url parse` is not used.

# split "text" at the first occurrence of "sep": {found, before, after}
def split-first [text: string, sep: string] {
    let i = ($text | str index-of $sep)
    if $i < 0 {
        {found: false, before: $text, after: ""}
    } else {
        {found: true, before: ($text | str substring 0..<$i), after: ($text | str substring ($i + ($sep | str length))..)}
    }
}

# split "text" at the last occurrence of "sep"
def split-last [text: string, sep: string] {
    let i = ($text | str index-of $sep --end)
    if $i < 0 {
        {found: false, before: $text, after: ""}
    } else {
        {found: true, before: ($text | str substring 0..<$i), after: ($text | str substring ($i + ($sep | str length))..)}
    }
}

def parse-url [url: string] {
    mut rest = $url
    mut scheme = ""
    mut authority = ""
    mut has_auth = false
    mut query = ""
    mut fragment = ""

    let f = (split-first $rest "#")
    if $f.found { $fragment = $f.after; $rest = $f.before }
    let q = (split-first $rest "?")
    if $q.found { $query = $q.after; $rest = $q.before }
    let c = (split-first $rest ":")
    if $c.found and ($c.before | str length) > 0 and not ($c.before | str contains "/") {
        $scheme = $c.before
        $rest = $c.after
    }
    if ($rest | str starts-with "//") {
        let r = ($rest | str substring 2..)
        let s = (split-first $r "/")
        if $s.found {
            $authority = $s.before
            $has_auth = true
            $rest = "/" + $s.after
        } else {
            $authority = $r
            $has_auth = true
            $rest = ""
        }
    }

    print $"Parsing ($url)"
    if ($scheme | str length) > 0 { print $"scheme: ($scheme)" }
    if $has_auth {
        mut hostport = $authority
        let a = (split-last $authority "@")
        if $a.found {
            $hostport = $a.after
            let u = (split-first $a.before ":")
            if $u.found {
                print $"username: ($u.before)"
                print $"password: ($u.after)"
            } else {
                print $"username: ($a.before)"
            }
        }
        mut host = $hostport
        mut port = ""
        let p = (split-last $hostport ":")
        if $p.found and not ($p.after | str contains "]") {
            $host = $p.before
            $port = $p.after
        }
        if ($host | str length) > 0 { print $"host: ($host)" }
        if ($port | str length) > 0 { print $"port: ($port)" }
    }
    if ($rest | str length) > 0 { print $"path: ($rest)" }
    if ($query | str length) > 0 { print $"query: ($query)" }
    if ($fragment | str length) > 0 { print $"fragment: ($fragment)" }
    print ""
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
for url in $urls { parse-url $url }
