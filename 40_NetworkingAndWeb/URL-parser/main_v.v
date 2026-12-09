// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding, so net.urllib is not used.
fn parse(url string) {
	mut rest := url
	mut scheme := ''
	mut authority := ''
	mut has_auth := false
	mut query := ''
	mut fragment := ''

	if i := rest.index('#') {
		fragment = rest[i + 1..]
		rest = rest[..i]
	}
	if i := rest.index('?') {
		query = rest[i + 1..]
		rest = rest[..i]
	}
	if i := rest.index(':') {
		if i > 0 && !rest[..i].contains('/') {
			scheme = rest[..i]
			rest = rest[i + 1..]
		}
	}
	if rest.starts_with('//') {
		rest = rest[2..]
		j := rest.index('/') or { rest.len }
		authority = rest[..j]
		has_auth = true
		rest = rest[j..]
	}

	println('Parsing ${url}')
	if scheme != '' {
		println('scheme: ${scheme}')
	}
	if has_auth {
		mut hostport := authority
		if at := authority.last_index('@') {
			userinfo := authority[..at]
			hostport = authority[at + 1..]
			if c := userinfo.index(':') {
				println('username: ${userinfo[..c]}')
				println('password: ${userinfo[c + 1..]}')
			} else {
				println('username: ${userinfo}')
			}
		}
		mut host := hostport
		mut port := ''
		if colon := hostport.last_index(':') {
			rb := hostport.last_index(']') or { -1 }
			if colon > rb {
				host = hostport[..colon]
				port = hostport[colon + 1..]
			}
		}
		if host != '' {
			println('host: ${host}')
		}
		if port != '' {
			println('port: ${port}')
		}
	}
	if rest != '' {
		println('path: ${rest}')
	}
	if query != '' {
		println('query: ${query}')
	}
	if fragment != '' {
		println('fragment: ${fragment}')
	}
	println('')
}

fn main() {
	urls := [
	'foo://example.com:8042/over/there?name=ferret#nose',
	'urn:example:animal:ferret:nose',
	'jdbc:mysql://test_user:ouupppssss@localhost:3306/sakila?profileSQL=true',
	'ftp://ftp.is.co.za/rfc/rfc1808.txt',
	'http://www.ietf.org/rfc/rfc2396.txt#header1',
	'ldap://[2001:db8::7]/c=GB?objectClass=one&objectClass=two',
	'mailto:John.Doe@example.com',
	'news:comp.infosystems.www.servers.unix',
	'tel:+1-816-555-1212',
	'telnet://192.0.2.16:80/',
	'urn:oasis:names:specification:docbook:dtd:xml:4.1.2',
	'ssh://alice@example.com',
	'https://bob:pass@example.com/place',
	'http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64',
	]
	for url in urls {
		parse(url)
	}
}
