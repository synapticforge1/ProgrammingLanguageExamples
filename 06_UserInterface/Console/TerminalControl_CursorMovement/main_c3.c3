// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int MAXX = 80; // fallback screen size (D65)
const int MAXY = 24;

fn void move_left() { io::print("\e[1D"); }
fn void move_right() { io::print("\e[1C"); }
fn void move_up() { io::print("\e[1A"); }
fn void move_down() { io::print("\e[1B"); }
fn void move_line_home() { io::print("\e[1G"); }
fn void move_line_end() { io::printf("\e[%dG", MAXX); }
fn void move_page_home() { io::print("\e[H"); }
fn void move_page_end() { io::printf("\e[%d;%dH", MAXY, MAXX); }

fn void main()
{
    io::print("\e[2J");     // clear the screen first
    io::print("\e[10;10H"); // an initial position
    move_left();
    move_right();
    move_up();
    move_down();
    move_line_home();
    move_line_end();
    move_page_home();
    move_page_end();
    io::print("\n");
}
