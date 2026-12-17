// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file held the delta_bearing placeholder; it now does this task.
const ESC: &str = "\x1b";
const MAXX: u32 = 80; // fallback screen size (D65)
const MAXY: u32 = 24;

fn move_left() { print!("{ESC}[1D"); }
fn move_right() { print!("{ESC}[1C"); }
fn move_up() { print!("{ESC}[1A"); }
fn move_down() { print!("{ESC}[1B"); }
fn move_line_home() { print!("{ESC}[1G"); }
fn move_line_end() { print!("{ESC}[{MAXX}G"); }
fn move_page_home() { print!("{ESC}[H"); }
fn move_page_end() { print!("{ESC}[{MAXY};{MAXX}H"); }

fn main() {
    print!("{ESC}[2J"); // clear the screen first
    print!("{ESC}[10;10H"); // an initial position
    move_left();
    move_right();
    move_up();
    move_down();
    move_line_home();
    move_line_end();
    move_page_home();
    move_page_end();
    println!();
}
