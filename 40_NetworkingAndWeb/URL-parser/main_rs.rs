---
[dependencies]
url = "2.5.9"
---
// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): url 2.5.9 or later (older versions have a known security problem).
use url::Url;

fn main() {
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
    ];

    for url_str in urls {
        // Parse the URL string
        let url = Url::parse(url_str).expect("Failed to parse URL");

        println!("Parsing {}", url_str);
        println!("scheme: {}", url.scheme());
        if !url.username().is_empty() {
            println!("username: {}", url.username());
        }
        if let Some(password) = url.password() {
            println!("password: {}", password);
        }
        if let Some(host) = url.host_str() {
            println!("host: {}", host);
        }
        if let Some(port) = url.port() {
            println!("port: {}", port);
        }
        // Note: Rust's url crate treats ';params' as part of the path
        // rather than a separate field like Python's legacy urlparse.
        if !url.path().is_empty() {
            println!("path: {}", url.path());
        }
        if let Some(query) = url.query() {
            println!("query: {}", query);
        }
        if let Some(fragment) = url.fragment() {
            println!("fragment: {}", fragment);
        }
        println!();
    }
}
