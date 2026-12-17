// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <print>
#include <string>

const std::string ESC = "\x1b";
const int MAXX = 80; // fallback screen size (D65)
const int MAXY = 24;

void move_left()      { std::print("{}[1D", ESC); }
void move_right()     { std::print("{}[1C", ESC); }
void move_up()        { std::print("{}[1A", ESC); }
void move_down()      { std::print("{}[1B", ESC); }
void move_line_home() { std::print("{}[1G", ESC); }
void move_line_end()  { std::print("{}[{}G", ESC, MAXX); }
void move_page_home() { std::print("{}[H", ESC); }
void move_page_end()  { std::print("{}[{};{}H", ESC, MAXY, MAXX); }

int main() {
    std::print("{}[2J", ESC);     // clear the screen first
    std::print("{}[10;10H", ESC); // an initial position
    move_left();
    move_right();
    move_up();
    move_down();
    move_line_home();
    move_line_end();
    move_page_home();
    move_page_end();
    std::print("\n");
    return 0;
}
