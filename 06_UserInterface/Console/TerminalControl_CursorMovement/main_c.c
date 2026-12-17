// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code's C solution needs conio.h and waits for keys; D65: ANSI codes instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>

#define ESC "\x1b"
#define MAXX 80 /* fallback screen size (D65) */
#define MAXY 24

static void move_left(void)      { printf(ESC "[1D"); }
static void move_right(void)     { printf(ESC "[1C"); }
static void move_up(void)        { printf(ESC "[1A"); }
static void move_down(void)      { printf(ESC "[1B"); }
static void move_line_home(void) { printf(ESC "[1G"); }
static void move_line_end(void)  { printf(ESC "[%dG", MAXX); }
static void move_page_home(void) { printf(ESC "[H"); }
static void move_page_end(void)  { printf(ESC "[%d;%dH", MAXY, MAXX); }

int main(void) {
    printf(ESC "[2J");     // clear the screen first
    printf(ESC "[10;10H"); // an initial position
    move_left();
    move_right();
    move_up();
    move_down();
    move_line_home();
    move_line_end();
    move_page_home();
    move_page_end();
    printf("\n");
    return 0;
}
