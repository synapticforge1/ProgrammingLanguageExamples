// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

enum ESC = "\x1b";
enum maxX = 80; // fallback screen size (D65)
enum maxY = 24;

void put(string code) { write(ESC ~ code); }

void moveLeft() { put("[1D"); }
void moveRight() { put("[1C"); }
void moveUp() { put("[1A"); }
void moveDown() { put("[1B"); }
void moveLineHome() { put("[1G"); }
void moveLineEnd() { writef("%s[%dG", ESC, maxX); }
void movePageHome() { put("[H"); }
void movePageEnd() { writef("%s[%d;%dH", ESC, maxY, maxX); }

void main()
{
    put("[2J");     // clear the screen first
    put("[10;10H"); // an initial position
    moveLeft();
    moveRight();
    moveUp();
    moveDown();
    moveLineHome();
    moveLineEnd();
    movePageHome();
    movePageEnd();
    writeln();
}
