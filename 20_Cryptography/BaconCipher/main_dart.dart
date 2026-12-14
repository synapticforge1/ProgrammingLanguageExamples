// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const codes = <String, String>{
  'a': "AAAAA", 'b': "AAAAB", 'c': "AAABA", 'd': "AAABB", 'e': "AABAA",
  'f': "AABAB", 'g': "AABBA", 'h': "AABBB", 'i': "ABAAA", 'j': "ABAAB",
  'k': "ABABA", 'l': "ABABB", 'm': "ABBAA", 'n': "ABBAB", 'o': "ABBBA",
  'p': "ABBBB", 'q': "BAAAA", 'r': "BAAAB", 's': "BAABA", 't': "BAABB",
  'u': "BABAA", 'v': "BABAB", 'w': "BABBA", 'x': "BABBB", 'y': "BBAAA",
  'z': "BBAAB", ' ': "BBBAA", // use ' ' to denote any non-letter
};

String baconEncode(String plainText, String message) {
  final pt = plainText.toLowerCase();
  final sb = StringBuffer();
  for (final c in pt.split('')) {
    if (c.compareTo('a') >= 0 && c.compareTo('z') <= 0) {
      sb.write(codes[c]);
    } else {
      sb.write(codes[' ']);
    }
  }
  final et = sb.toString();
  final mg = message.toLowerCase(); // 'A's to be in lower case, 'B's in upper case
  final out = StringBuffer();
  var count = 0;
  for (final c in mg.split('')) {
    if (c.compareTo('a') >= 0 && c.compareTo('z') <= 0) {
      if (et[count] == 'A') {
        out.write(c);
      } else {
        out.write(c.toUpperCase()); // upper case equivalent
      }
      count++;
      if (count == et.length) break;
    } else {
      out.write(c);
    }
  }
  return out.toString();
}

String baconDecode(String message) {
  final sb = StringBuffer();
  for (final c in message.split('')) {
    if (c.compareTo('a') >= 0 && c.compareTo('z') <= 0) {
      sb.write('A');
    } else if (c.compareTo('A') >= 0 && c.compareTo('Z') <= 0) {
      sb.write('B');
    }
  }
  final et = sb.toString();
  final out = StringBuffer();
  for (var i = 0; i < et.length; i += 5) {
    final quintet = et.substring(i, i + 5);
    for (final e in codes.entries) {
      if (e.value == quintet) {
        out.write(e.key);
        break;
      }
    }
  }
  return out.toString();
}

void main() {
  final plainText = "the quick brown fox jumps over the lazy dog";
  final message = "bacon's cipher is a method of steganography created by francis bacon. "
      "this task is to implement a program for encryption and decryption of "
      "plaintext using the simple alphabet of the baconian cipher or some "
      "other kind of representation of this alphabet (make anything signify anything). "
      "the baconian alphabet may optionally be extended to encode all lower "
      "case characters individually and/or adding a few punctuation characters "
      "such as the space.";
  final cipherText = baconEncode(plainText, message);
  print("Cipher text ->\n$cipherText");
  final decodedText = baconDecode(cipherText);
  print("\nHidden text ->\n$decodedText");
}
