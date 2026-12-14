// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// define base64 data; in this case the data is the string shown in expected_output.txt
const base64 = Buffer.from('VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=', 'base64');
// <Buffer>.toString() is a built-in method.
console.log(base64.toString());
