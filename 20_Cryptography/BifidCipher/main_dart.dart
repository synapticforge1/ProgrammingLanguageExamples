// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Bifid {
  final int n;
  final List<List<String>> grid = [];
  final Map<String, List<int>> coordinates = {};

  Bifid(this.n, String text) {
    if (text.length != n * n) {
      throw ArgumentError('Incorrect length of text');
    }
    for (var row = 0; row < n; row++) {
      final cells = <String>[];
      for (var col = 0; col < n; col++) {
        final ch = text[row * n + col];
        cells.add(ch);
        coordinates[ch] = [row, col];
      }
      grid.add(cells);
    }
    if (n == 5) {
      coordinates['J'] = coordinates['I']!;
    }
  }

  // Letters that are not in the square (spaces) are ignored.
  String encrypt(String text) {
    final rowOne = <int>[];
    final rowTwo = <int>[];
    for (final ch in text.split('')) {
      final coordinate = coordinates[ch];
      if (coordinate != null) {
        rowOne.add(coordinate[0]);
        rowTwo.add(coordinate[1]);
      }
    }
    rowOne.addAll(rowTwo);
    final result = StringBuffer();
    for (var i = 0; i < rowOne.length - 1; i += 2) {
      result.write(grid[rowOne[i]][rowOne[i + 1]]);
    }
    return result.toString();
  }

  String decrypt(String text) {
    final row = <int>[];
    for (final ch in text.split('')) {
      final coordinate = coordinates[ch];
      if (coordinate != null) {
        row.add(coordinate[0]);
        row.add(coordinate[1]);
      }
    }
    final middle = row.length ~/ 2;
    final result = StringBuffer();
    for (var i = 0; i < middle; i++) {
      result.write(grid[row[i]][row[middle + i]]);
    }
    return result.toString();
  }

  // Prints the square the way Python's pprint prints a tuple of tuples.
  void display() {
    for (var r = 0; r < n; r++) {
      final cells = grid[r].map((c) => "'$c'").join(', ');
      print((r == 0 ? '((' : ' (') + cells + (r == n - 1 ? '))' : '),'));
    }
  }
}

void runTest(Bifid bifid, String message) {
  bifid.display();
  print('Message  : $message');
  final encrypted = bifid.encrypt(message);
  print('Encrypted: $encrypted');
  print('Decrypted: ${bifid.decrypt(encrypted)}');
  print('');
}

void main() {
  const text = 'The invasion will start on the first of January';
  final typical = Bifid(5, 'ABCDEFGHIKLMNOPQRSTUVWXYZ');
  final example = Bifid(5, 'BGWKZQPNDSIOAXEFCLUMTHYVR');
  final playfire = Bifid(5, 'PLAYFIREXMBCDGHKNOQSTUVWZ');
  final alnum = Bifid(6, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789');

  runTest(typical, 'ATTACKATDAWN');
  runTest(example, 'FLEEATONCE');
  runTest(typical, 'FLEEATONCE');
  runTest(playfire, text.toUpperCase().replaceAll('J', 'I'));
  runTest(alnum, text.toUpperCase());
}
