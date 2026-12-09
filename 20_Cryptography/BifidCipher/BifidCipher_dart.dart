import 'dart:math' show sqrt, ceil;
import 'package:collection/collection.dart';

typedef Square = List<List<String>>;
typedef PolybiusMap = Map<String, Tuple<int, int>>;

Iterable<List<T>> group<T>(Iterable<T> it, int n) {
  return partition(it, n);
}

Square polybiusSquare(String alphabet) {
  int size = ceil(sqrt(alphabet.length)).toInt();
  return group(alphabet.split(''), size).toList();
}

PolybiusMap polybiusMap(Square square) {
  var map = <String, Tuple<int, int>>{};
  for (int i = 0; i < square.length; i++) {
    for (int j = 0; j < square[i].length; j++) {
      map[square[i][j]] = Tuple(i + 1, j + 1);
    }
  }
  return map;
}

String encrypt(String message, Square square) {
  var map = polybiusMap(square);
  var pairs = group(message.split('').expand((c) => map[c] ?? []), 2);
  return pairs
      .map((pair) => square[pair[0].item1 - 1][pair[0].item2 - 1])
      .join();
}

String decrypt(String message, Square square) {
  var map = polybiusMap(square);
  var pairs =
      group(message.split('').expand((c) => map[c] ?? []), message.length);
  return pairs
      .map((pair) => square[pair[0].item1 - 1][pair[0].item2 - 1])
      .join();
}

String normalize(String message) {
  return message.toUpperCase().replaceAll('J', 'I');
}

void main() {
  var typicalPolybiusSquare = polybiusSquare(
    "ABCDEFGHIKLMNOPQRSTUVWXYZ".split('').join(),
  );
  var examplePolybiusSquare = polybiusSquare(
    "BGWKZQPNDSIOAXEFCLUMTHYVR".split('').join(),
  );
  var testCases = [
    Tuple("ATTACKATDAWN", typicalPolybiusSquare),
    Tuple("FLEEATONCE", examplePolybiusSquare),
    Tuple("FLEEATONCE", typicalPolybiusSquare),
    Tuple(
      normalize("The invasion will start on the first of January"),
      polybiusSquare("PLAYFIREXMBCDGHKNOQSTUVWZ".split('').join()),
    ),
    Tuple(
      "The invasion will start on the first of January".toUpperCase(),
      polybiusSquare("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789".split('').join()),
    ),
  ];

  for (var testCase in testCases) {
    var message = testCase.item1;
    var square = testCase.item2;
    print(square);
    print("Message  : $message");
    var encrypted = encrypt(message, square);
    print("Encrypted: $encrypted");
    var decrypted = decrypt(encrypted, square);
    print("Decrypted: $decrypted");
    print("");
  }
}

class Tuple<T1, T2> {
  final T1 item1;
  final T2 item2;

  Tuple(this.item1, this.item2);
}
