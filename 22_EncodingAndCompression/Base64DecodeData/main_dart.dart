// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import 'dart:convert';

void main() {
  var encoded = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";
  var decoded = utf8.decode(base64.decode(encoded));
  print(decoded);
}
