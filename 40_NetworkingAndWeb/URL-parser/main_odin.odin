// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// RFC 3986 generic syntax: scheme, authority, path, query, fragment (Appendix B), then [userinfo@]host[:port].
// No normalization, no percent-decoding.
parse :: proc(url: string) {
	rest := url
	scheme, auth, query, frag: string
	has_scheme, has_auth, has_query, has_frag: bool

	i := strings.index_byte(rest, '#')
	if i >= 0 { frag = rest[i+1:]; has_frag = true; rest = rest[:i] }
	i = strings.index_byte(rest, '?')
	if i >= 0 { query = rest[i+1:]; has_query = true; rest = rest[:i] }
	i = strings.index_byte(rest, ':')
	if i > 0 && strings.index_byte(rest[:i], '/') < 0 { scheme = rest[:i]; has_scheme = true; rest = rest[i+1:] }
	if len(rest) >= 2 && rest[0] == '/' && rest[1] == '/' {
		rest = rest[2:]
		j := strings.index_byte(rest, '/')
		if j < 0 { j = len(rest) }
		auth = rest[:j]
		has_auth = true
		rest = rest[j:]
	}

	fmt.printfln("Parsing %s", url)
	if has_scheme { fmt.printfln("scheme: %s", scheme) }
	if has_auth {
		hostport := auth
		at := strings.last_index_byte(auth, '@')
		if at >= 0 {
			userinfo := auth[:at]
			hostport = auth[at+1:]
			c := strings.index_byte(userinfo, ':')
			if c >= 0 {
				fmt.printfln("username: %s", userinfo[:c])
				fmt.printfln("password: %s", userinfo[c+1:])
			} else {
				fmt.printfln("username: %s", userinfo)
			}
		}
		host, port := hostport, ""
		rb := strings.index_byte(hostport, ']')
		colon := strings.last_index_byte(hostport, ':')
		if colon > rb { host = hostport[:colon]; port = hostport[colon+1:] }
		if len(host) > 0 { fmt.printfln("host: %s", host) }
		if len(port) > 0 { fmt.printfln("port: %s", port) }
	}
	if len(rest) > 0 { fmt.printfln("path: %s", rest) }
	if has_query && len(query) > 0 { fmt.printfln("query: %s", query) }
	if has_frag && len(frag) > 0 { fmt.printfln("fragment: %s", frag) }
	fmt.println()
}

main :: proc() {
	urls := [?]string{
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
	}
	for u in urls { parse(u) }
}
