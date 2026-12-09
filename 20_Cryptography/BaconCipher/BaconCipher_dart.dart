import 'dart:collection';

void main() {
  String plainText = "the quick brown fox jumps over the lazy dog";
  String message =
      "bacon's cipher is a method of steganography created by francis bacon. "
      "this task is to implement a program for encryption and decryption of "
      "plaintext using the simple alphabet of the baconian cipher or some "
      "other kind of representation of this alphabet (make anything signify anything). "
      "the baconian alphabet may optionally be extended to encode all lower "
      "case characters individually and/or adding a few punctuation characters "
      "such as the space.";
  String cipherText = encode(plainText, message);
  print("Cipher text ->\n$cipherText");
  String decodedText = decode(cipherText);
  print("\nHidden text ->\n$decodedText");
}

final Map<String, String> codes = {
  'a': "AAAAA",
  'b': "AAAAB",
  'c': "AAABA",
  'd': "AAABB",
  'e': "AABAA",
  'f': "AABAB",
  'g': "AABBA",
  'h': "AABBB",
  'i': "ABAAA",
  'j': "ABAAB",
  'k': "ABABA",
  'l': "ABABB",
  'm': "ABBAA",
  'n': "ABBAB",
  'o': "ABBBA",
  'p': "ABBBB",
  'q': "BAAAA",
  'r': "BAAAB",
  's': "BAABA",
  't': "BAABB",
  'u': "BABAA",
  'v': "BABAB",
  'w': "BABBA",
  'x': "BABBB",
  'y': "BBAAA",
  'z': "BBAAB",
  ' ': "BBBAA", // use ' ' to denote any non-letter
};

String encode(String plainText, String message) {
  String pt = plainText.toLowerCase();
  StringBuffer sb = StringBuffer();
  for (int i = 0; i < pt.length; i++) {
    String character = pt[i];
    if (character.codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
        character.codeUnitAt(0) <= 'z'.codeUnitAt(0)) {
      sb.write(codes[character]);
    } else {
      sb.write(codes[' ']);
    }
  }
  String et = sb.toString();
  String mg =
      message.toLowerCase(); // 'A's to be in lower case, 'B's in upper case
  sb.clear();
  int count = 0;
  for (int i = 0; i < mg.length; i++) {
    String character = mg[i];
    if (character.codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
        character.codeUnitAt(0) <= 'z'.codeUnitAt(0)) {
      if (et[count] == 'A') {
        sb.write(character);
      } else {
        sb.write(character.toUpperCase());
      }
      count++;
      if (count == et.length) break;
    } else {
      sb.write(character);
    }
  }
  return sb.toString();
}

String decode(String message) {
  StringBuffer sb = StringBuffer();
  for (int i = 0; i < message.length; i++) {
    String character = message[i];
    if (character.codeUnitAt(0) >= 'a'.codeUnitAt(0) &&
        character.codeUnitAt(0) <= 'z'.codeUnitAt(0)) {
      sb.write('A');
    } else if (character.codeUnitAt(0) >= 'A'.codeUnitAt(0) &&
        character.codeUnitAt(0) <= 'Z'.codeUnitAt(0)) {
      sb.write('B');
    }
  }
  String et = sb.toString();
  sb.clear();
  for (int i = 0; i < et.length; i += 5) {
    String quintet = et.substring(i, i + 5);
    String key =
        codes.keys.firstWhere((k) => codes[k] == quintet, orElse: () => ' ');
    sb.write(key);
  }
  return sb.toString();
}
