// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (Node-style Buffer encoding as on the page, reading the saved favicon.ico). See ATTRIBUTION.md.
const fs = require('fs');

// The page's Node example calls Buffer(...).toString('base64'); here the bytes come from the saved favicon.ico.
console.log(Buffer.from(fs.readFileSync('favicon.ico')).toString('base64'));
