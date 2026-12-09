// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding.
func parse(url string) {
	rest := url
	var scheme, authority, query, fragment string
	hasScheme, hasAuth := false, false

	if i := strings.IndexByte(rest, '#'); i >= 0 {
		fragment = rest[i+1:]
		rest = rest[:i]
	}
	if i := strings.IndexByte(rest, '?'); i >= 0 {
		query = rest[i+1:]
		rest = rest[:i]
	}
	if i := strings.IndexByte(rest, ':'); i > 0 && !strings.Contains(rest[:i], "/") {
		hasScheme = true
		scheme = rest[:i]
		rest = rest[i+1:]
	}
	if strings.HasPrefix(rest, "//") {
		rest = rest[2:]
		j := strings.IndexByte(rest, '/')
		if j < 0 {
			j = len(rest)
		}
		hasAuth = true
		authority = rest[:j]
		rest = rest[j:]
	}

	fmt.Println("Parsing " + url)
	if hasScheme {
		fmt.Println("scheme: " + scheme)
	}
	if hasAuth {
		hostport := authority
		if at := strings.LastIndexByte(authority, '@'); at >= 0 {
			userinfo := authority[:at]
			hostport = authority[at+1:]
			if colon := strings.IndexByte(userinfo, ':'); colon >= 0 {
				fmt.Println("username: " + userinfo[:colon])
				fmt.Println("password: " + userinfo[colon+1:])
			} else {
				fmt.Println("username: " + userinfo)
			}
		}
		host, port := hostport, ""
		rb := strings.IndexByte(hostport, ']')
		if colon := strings.LastIndexByte(hostport, ':'); colon > rb {
			host = hostport[:colon]
			port = hostport[colon+1:]
		}
		if host != "" {
			fmt.Println("host: " + host)
		}
		if port != "" {
			fmt.Println("port: " + port)
		}
	}
	if rest != "" {
		fmt.Println("path: " + rest)
	}
	if query != "" {
		fmt.Println("query: " + query)
	}
	if fragment != "" {
		fmt.Println("fragment: " + fragment)
	}
	fmt.Println()
}

func main() {
	urls := []string{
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
	for _, url := range urls {
		parse(url)
	}
}
