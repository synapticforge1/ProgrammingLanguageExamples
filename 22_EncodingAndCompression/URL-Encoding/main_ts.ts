// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D33): loops over two test strings (added "Hello, World! ~-._*'()+ é€"); encodeURIComponent(utf8.encode(url)) escaped the UTF-8 bytes twice and kept "-._~!*'()", so each UTF-8 byte that is not 0-9, A-Z or a-z is now percent-encoded by a regex (task: only those stay).
// @ts-ignore
import utf8 from 'npm:utf8@3.0.0';

(function main() {
    for (const url of ["http://foo bar/", "Hello, World! ~-._*'()+ é€"]) {
        const encodedUrl = utf8.encode(url)
            .replace(/[^0-9A-Za-z]/g, (c: string) => '%' + c.charCodeAt(0).toString(16).toUpperCase().padStart(2, '0'));
        console.log(encodedUrl);
    }
})()
