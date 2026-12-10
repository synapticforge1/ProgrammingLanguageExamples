// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import 'dart:io';

const dirs = [
  [1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]
];
const nRows = 10;
const nCols = 10;
const gridSize = nRows * nCols;
const minWords = 25;

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
int state = 12345;

// Next pseudo-random integer in 0..n-1.
int rnd(int n) {
  state = (state * 1664525 + 1013904223) & 0xFFFFFFFF;
  return (state >> 8) % n;
}

void shuffle(List<String> a) {
  for (int i = a.length - 1; i > 0; i--) {
    final j = rnd(i + 1);
    final t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
}

class Grid {
  int numAttempts = 0;
  final List<List<String>> cells =
      List.generate(nRows, (_) => List.filled(nCols, ' '));
  final List<String> solutions = [];
}

List<String> readWords(String fileName) {
  final maxLen = nRows > nCols ? nRows : nCols;
  final rx = RegExp('^[a-z]{3,$maxLen}\$');
  final words = <String>[];
  for (final line in File(fileName).readAsLinesSync()) {
    final s = line.trim().toLowerCase();
    if (rx.hasMatch(s)) words.add(s);
  }
  return words;
}

int placeMessage(Grid grid, String msg) {
  msg = msg.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
  final messageLen = msg.length;
  if (messageLen > 0 && messageLen < gridSize) {
    final gapSize = gridSize ~/ messageLen;
    for (int i = 0; i < messageLen; i++) {
      final pos = i * gapSize + rnd(gapSize + 1);
      grid.cells[pos ~/ nCols][pos % nCols] = msg[i];
    }
    return messageLen;
  }
  return 0;
}

int tryLocation(Grid grid, String word, int dir, int pos) {
  final r = pos ~/ nCols;
  final c = pos % nCols;
  final len = word.length;

  // check bounds
  if ((dirs[dir][0] == 1 && (len + c) > nCols) ||
      (dirs[dir][0] == -1 && (len - 1) > c) ||
      (dirs[dir][1] == 1 && (len + r) > nRows) ||
      (dirs[dir][1] == -1 && (len - 1) > r)) {
    return 0;
  }

  int rr = r, cc = c, overlaps = 0;

  // check cells
  for (int i = 0; i < len; i++) {
    if (grid.cells[rr][cc] != ' ' && grid.cells[rr][cc] != word[i]) return 0;
    cc += dirs[dir][0];
    rr += dirs[dir][1];
  }

  // place
  rr = r;
  cc = c;
  for (int i = 0; i < len; i++) {
    if (grid.cells[rr][cc] == word[i]) {
      overlaps++;
    } else {
      grid.cells[rr][cc] = word[i];
    }
    if (i < len - 1) {
      cc += dirs[dir][0];
      rr += dirs[dir][1];
    }
  }

  final lettersPlaced = len - overlaps;
  if (lettersPlaced > 0) {
    grid.solutions.add('${word.padRight(10)} ($c,$r)($cc,$rr)');
  }
  return lettersPlaced;
}

int tryPlaceWord(Grid grid, String word) {
  final randDir = rnd(dirs.length);
  final randPos = rnd(gridSize);
  for (int d = 0; d < dirs.length; d++) {
    final dir = (d + randDir) % dirs.length;
    for (int p = 0; p < gridSize; p++) {
      final pos = (p + randPos) % gridSize;
      final lettersPlaced = tryLocation(grid, word, dir, pos);
      if (lettersPlaced > 0) return lettersPlaced;
    }
  }
  return 0;
}

Grid? createWordSearch(List<String> words) {
  Grid? grid;
  int numAttempts = 0;
  while (++numAttempts <= 100) {
    shuffle(words);
    grid = Grid();
    final messageLen = placeMessage(grid, 'Rosetta Code');
    final target = gridSize - messageLen;
    int cellsFilled = 0;
    for (final word in words) {
      cellsFilled += tryPlaceWord(grid, word);
      if (cellsFilled == target) {
        if (grid.solutions.length >= minWords) {
          grid.numAttempts = numAttempts;
          return grid;
        }
        break; // grid is full but we didn't pack enough words, start over
      }
    }
  }
  return grid;
}

void printResult(Grid? grid) {
  if (grid == null || grid.numAttempts == 0) {
    print('No grid to display');
    return;
  }
  final size = grid.solutions.length;
  print('Attempts: ${grid.numAttempts}');
  print('Number of words: $size');
  print('\n     0  1  2  3  4  5  6  7  8  9\n');
  for (int r = 0; r < nRows; r++) {
    final sb = StringBuffer('$r   ');
    for (int c = 0; c < nCols; c++) {
      sb.write(' ${grid.cells[r][c]} ');
    }
    print(sb.toString());
  }
  print('');
  for (int i = 0; i < size - 1; i += 2) {
    print('${grid.solutions[i]}   ${grid.solutions[i + 1]}');
  }
  if (size % 2 == 1) print(grid.solutions[size - 1]);
}

void main() {
  printResult(createWordSearch(readWords('rsc/unixdict.txt')));
}
