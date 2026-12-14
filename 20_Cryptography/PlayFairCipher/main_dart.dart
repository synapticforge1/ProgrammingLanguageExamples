// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
enum PlayfairOption { noQ, iEqualsJ }

class Playfair {
  final String keyword;
  final PlayfairOption pfo;
  final List<List<String>> table = List.generate(5, (_) => List.filled(5, ''));

  Playfair(this.keyword, this.pfo) {
    // Build table.
    final used = List<bool>.filled(26, false);
    if (pfo == PlayfairOption.noQ) {
      used[16] = true; // Q used
    } else {
      used[9] = true; // J used
    }
    final alphabet = keyword.toUpperCase() + 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    var i = 0, j = 0;
    for (var k = 0; k < alphabet.length; k++) {
      final c = alphabet[k];
      if (c.compareTo('A') < 0 || c.compareTo('Z') > 0) continue;
      final d = c.codeUnitAt(0) - 65;
      if (!used[d]) {
        table[i][j] = c;
        used[d] = true;
        j++;
        if (j == 5) {
          i++;
          if (i == 5) break; // table has been filled
          j = 0;
        }
      }
    }
  }

  String getCleanText(String plainText) {
    final upper = plainText.toUpperCase();
    final clean = StringBuffer();
    var prev = '';
    var length = 0;
    var last = '';
    for (var i = 0; i < upper.length; i++) {
      var next = upper[i];
      if (next.compareTo('A') < 0 || next.compareTo('Z') > 0 || (next == 'Q' && pfo == PlayfairOption.noQ)) continue;
      if (next == 'J' && pfo == PlayfairOption.iEqualsJ) next = 'I';
      if (next != prev) {
        clean.write(next);
        length += 1;
      } else {
        clean.write('X');
        clean.write(next);
        length += 2;
      }
      last = next;
      prev = next;
    }
    if (length % 2 == 1) {
      // Dangling letter at end so add another letter to complete digram.
      clean.write(last != 'X' ? 'X' : 'Z');
    }
    return clean.toString();
  }

  List<int> findChar(String c) {
    for (var i = 0; i < 5; i++) {
      for (var j = 0; j < 5; j++) {
        if (table[i][j] == c) return [i, j];
      }
    }
    return [-1, -1];
  }

  String encode(String plainText) {
    final clean = getCleanText(plainText);
    final cipher = StringBuffer();
    final l = clean.length;
    for (var i = 0; i < l; i += 2) {
      final p1 = findChar(clean[i]);
      final p2 = findChar(clean[i + 1]);
      final row1 = p1[0], col1 = p1[1], row2 = p2[0], col2 = p2[1];
      if (row1 == row2) {
        cipher.write(table[row1][(col1 + 1) % 5]);
        cipher.write(table[row2][(col2 + 1) % 5]);
      } else if (col1 == col2) {
        cipher.write(table[(row1 + 1) % 5][col1]);
        cipher.write(table[(row2 + 1) % 5][col2]);
      } else {
        cipher.write(table[row1][col2]);
        cipher.write(table[row2][col1]);
      }
      if (i < l - 2) cipher.write(' ');
    }
    return cipher.toString();
  }

  String decode(String cipherText) {
    final decoded = StringBuffer();
    final l = cipherText.length;
    // cipherText will include spaces so we need to skip them.
    for (var i = 0; i < l; i += 3) {
      final p1 = findChar(cipherText[i]);
      final p2 = findChar(cipherText[i + 1]);
      final row1 = p1[0], col1 = p1[1], row2 = p2[0], col2 = p2[1];
      if (row1 == row2) {
        decoded.write(table[row1][(col1 + 4) % 5]);
        decoded.write(table[row2][(col2 + 4) % 5]);
      } else if (col1 == col2) {
        decoded.write(table[(row1 + 4) % 5][col1]);
        decoded.write(table[(row2 + 4) % 5][col2]);
      } else {
        decoded.write(table[row1][col2]);
        decoded.write(table[row2][col1]);
      }
      if (i < l - 3) decoded.write(' ');
    }
    return decoded.toString();
  }

  void printTable() {
    print('The table to be used is :\n');
    for (final row in table) {
      print(row.join(' '));
    }
  }
}

void main() {
  // Fixed input (the task's example).
  final pf = Playfair('Playfair example', PlayfairOption.iEqualsJ); // J = I
  pf.printTable();
  final encoded = pf.encode('Hide the gold in...the TREESTUMP!!!');
  print('\nEncoded text is : $encoded');
  print('Decoded text is : ${pf.decode(encoded)}');
}
