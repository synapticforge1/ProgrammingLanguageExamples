// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
(function main() {
    const urls = [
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
    ];

    for (const u of urls) {
        const parsedUrl = new URL(u);

        console.log('Parsing ' + u);
        console.log('scheme: ' + parsedUrl.protocol.slice(0, -1));
        if (parsedUrl.username) console.log('username: ' + parsedUrl.username);
        if (parsedUrl.password) console.log('password: ' + parsedUrl.password);
        if (parsedUrl.hostname) console.log('host: ' + parsedUrl.hostname);
        if (parsedUrl.port) console.log('port: ' + parsedUrl.port);
        if (parsedUrl.pathname) console.log('path: ' + parsedUrl.pathname);
        if (parsedUrl.search) console.log('query: ' + parsedUrl.search.slice(1));
        if (parsedUrl.hash) console.log('fragment: ' + parsedUrl.hash.slice(1));
        console.log('');
    }
})()
