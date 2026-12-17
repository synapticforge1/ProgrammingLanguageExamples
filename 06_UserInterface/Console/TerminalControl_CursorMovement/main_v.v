// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const esc = '\x1b'
const maxx = 80 // fallback screen size (D65)
const maxy = 24

fn put(code string) {
	print(esc + code)
}

fn move_left() {
	put('[1D')
}

fn move_right() {
	put('[1C')
}

fn move_up() {
	put('[1A')
}

fn move_down() {
	put('[1B')
}

fn move_line_home() {
	put('[1G')
}

fn move_line_end() {
	put('[${maxx}G')
}

fn move_page_home() {
	put('[H')
}

fn move_page_end() {
	put('[${maxy};${maxx}H')
}

fn main() {
	put('[2J') // clear the screen first
	put('[10;10H') // an initial position
	move_left()
	move_right()
	move_up()
	move_down()
	move_line_home()
	move_line_end()
	move_page_home()
	move_page_end()
	println('')
}
