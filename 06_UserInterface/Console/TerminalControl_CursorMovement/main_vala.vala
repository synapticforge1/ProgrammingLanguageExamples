// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int MAXX = 80; // fallback screen size (D65)
const int MAXY = 24;

void move_left() { print("\x1b[1D"); }
void move_right() { print("\x1b[1C"); }
void move_up() { print("\x1b[1A"); }
void move_down() { print("\x1b[1B"); }
void move_line_home() { print("\x1b[1G"); }
void move_line_end() { print("\x1b[%dG", MAXX); }
void move_page_home() { print("\x1b[H"); }
void move_page_end() { print("\x1b[%d;%dH", MAXY, MAXX); }

void main() {
    print("\x1b[2J");     // clear the screen first
    print("\x1b[10;10H"); // an initial position
    move_left();
    move_right();
    move_up();
    move_down();
    move_line_home();
    move_line_end();
    move_page_home();
    move_page_end();
    print("\n");
}
