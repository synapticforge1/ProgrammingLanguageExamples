// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py. Dart's standard library has no SHA-1, so it is written by hand (one block per message).
import 'dart:convert';

int rol(int x, int n) => ((x << n) | (x >> (32 - n))) & 0xFFFFFFFF;

// SHA-1 of a message shorter than 56 bytes (a single 64-byte block).
List<int> sha1(List<int> msg) {
  final block = List<int>.filled(64, 0);
  for (var i = 0; i < msg.length; i++) {
    block[i] = msg[i];
  }
  block[msg.length] = 0x80;
  final bits = msg.length * 8;
  for (var i = 0; i < 8; i++) {
    block[63 - i] = (bits >> (8 * i)) & 0xFF;
  }
  final w = List<int>.filled(80, 0);
  for (var i = 0; i < 16; i++) {
    w[i] = (block[4 * i] << 24) | (block[4 * i + 1] << 16) | (block[4 * i + 2] << 8) | block[4 * i + 3];
  }
  for (var i = 16; i < 80; i++) {
    w[i] = rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
  }
  final h = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0];
  var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4];
  for (var i = 0; i < 80; i++) {
    int f, k;
    if (i < 20) {
      f = (b & c) | ((~b & 0xFFFFFFFF) & d);
      k = 0x5A827999;
    } else if (i < 40) {
      f = b ^ c ^ d;
      k = 0x6ED9EBA1;
    } else if (i < 60) {
      f = (b & c) | (b & d) | (c & d);
      k = 0x8F1BBCDC;
    } else {
      f = b ^ c ^ d;
      k = 0xCA62C1D6;
    }
    final t = (rol(a, 5) + f + e + k + w[i]) & 0xFFFFFFFF;
    e = d;
    d = c;
    c = rol(b, 30);
    b = a;
    a = t;
  }
  h[0] = (h[0] + a) & 0xFFFFFFFF;
  h[1] = (h[1] + b) & 0xFFFFFFFF;
  h[2] = (h[2] + c) & 0xFFFFFFFF;
  h[3] = (h[3] + d) & 0xFFFFFFFF;
  h[4] = (h[4] + e) & 0xFFFFFFFF;
  return [for (var i = 0; i < 20; i++) (h[i ~/ 4] >> (24 - 8 * (i % 4))) & 0xFF];
}

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
List<int> sha1Xor(List<int> data, String key) {
  final mask = sha1(utf8.encode(key));
  return [for (var i = 0; i < data.length; i++) data[i] ^ mask[i % mask.length]];
}

void main() {
  const text = 'Default Secret Message';
  const key = 'standard-key';
  final enc = sha1Xor(utf8.encode(text), key);
  final dec = sha1Xor(enc, key);
  print('Message:   $text');
  print('Encrypted: ${enc.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}');
  print('Decrypted: ${utf8.decode(dec)}');
}
