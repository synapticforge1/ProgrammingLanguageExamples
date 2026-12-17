// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

const esc = '\x1b';
const maxX = 80; // fallback screen size (D65)
const maxY = 24;

void put(String code) => stdout.write(esc + code);

void moveLeft() => put('[1D');
void moveRight() => put('[1C');
void moveUp() => put('[1A');
void moveDown() => put('[1B');
void moveLineHome() => put('[1G');
void moveLineEnd() => put('[${maxX}G');
void movePageHome() => put('[H');
void movePageEnd() => put('[$maxY;${maxX}H');

void main() {
  put('[2J'); // clear the screen first
  put('[10;10H'); // an initial position
  moveLeft();
  moveRight();
  moveUp();
  moveDown();
  moveLineHome();
  moveLineEnd();
  movePageHome();
  movePageEnd();
  stdout.write('\n');
}
