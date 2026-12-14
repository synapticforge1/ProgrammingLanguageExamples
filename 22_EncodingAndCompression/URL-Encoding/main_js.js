// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (encodeURIComponent keeps "-._~!*'()", so those are escaped too). See ATTRIBUTION.md.
for (var normal of ['http://foo bar/', "Hello, World! ~-._*'()+ é€"]) {
    var encoded = encodeURIComponent(normal).replace(/[-._~!*'()]/g,
        c => '%' + c.charCodeAt(0).toString(16).toUpperCase());
    console.log(encoded);
}
