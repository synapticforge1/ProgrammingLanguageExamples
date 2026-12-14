// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Bifid cipher in V.
// Each plaintext letter becomes its (row, column) pair; the row digits of the whole message
// are written first, then the column digits, and the concatenated stream is re-paired and
// mapped back through the square. Decryption reverses the process.
struct Cipher {
	square [][]u8
	pos    map[u8][2]int
	dim    int
}

fn new_cipher(rows []string) Cipher {
	mut square := [][]u8{}
	mut pos := map[u8][2]int{}
	for r, row in rows {
		square << row.bytes()
		for c, ch in row.bytes() {
			pos[ch] = [r, c]!
		}
	}
	if rows.len == 5 {
		// I and J share a cell in a 5x5 square
		pos[u8(`J`)] = pos[u8(`I`)]
	}
	return Cipher{
		square: square
		pos: pos
		dim: rows.len
	}
}

// Letters that are not in the square (spaces) are ignored.
fn (c Cipher) filter(msg string) []u8 {
	mut out := []u8{cap: msg.len}
	for ch in msg.bytes() {
		if ch in c.pos {
			out << ch
		}
	}
	return out
}

fn (c Cipher) encrypt(raw string) string {
	msg := c.filter(raw)
	mut digits := []int{cap: 2 * msg.len}
	for ch in msg {
		p := c.pos[ch]
		digits << p[0]
	}
	for ch in msg {
		p := c.pos[ch]
		digits << p[1]
	}
	mut out := []u8{cap: msg.len}
	for i := 0; i < digits.len; i += 2 {
		out << c.square[digits[i]][digits[i + 1]]
	}
	return out.bytestr()
}

fn (c Cipher) decrypt(raw string) string {
	msg := c.filter(raw)
	mut digits := []int{cap: 2 * msg.len}
	for ch in msg {
		p := c.pos[ch]
		digits << p[0]
		digits << p[1]
	}
	n := msg.len
	mut out := []u8{cap: n}
	for i in 0 .. n {
		out << c.square[digits[i]][digits[n + i]]
	}
	return out.bytestr()
}

// Prints the square the way Python's pprint prints a tuple of tuples.
fn (c Cipher) display() {
	for r, row in c.square {
		mut cells := []string{}
		for ch in row {
			cells << "'${ch.ascii_str()}'"
		}
		start := if r == 0 { '((' } else { ' (' }
		end := if r == c.dim - 1 { '))' } else { '),' }
		println(start + cells.join(', ') + end)
	}
}

fn show(c Cipher, msg string) {
	c.display()
	println('Message  : ${msg}')
	enc := c.encrypt(msg)
	println('Encrypted: ${enc}')
	println('Decrypted: ${c.decrypt(enc)}')
	println('')
}

fn main() {
	typical := new_cipher(['ABCDE', 'FGHIK', 'LMNOP', 'QRSTU', 'VWXYZ'])
	example := new_cipher(['BGWKZ', 'QPNDS', 'IOAXE', 'FCLUM', 'THYVR'])
	playfire := new_cipher(['PLAYF', 'IREXM', 'BCDGH', 'KNOQS', 'TUVWZ'])
	alnum := new_cipher(['ABCDEF', 'GHIJKL', 'MNOPQR', 'STUVWX', 'YZ0123', '456789'])
	text := 'The invasion will start on the first of January'
	show(typical, 'ATTACKATDAWN')
	show(example, 'FLEEATONCE')
	show(typical, 'FLEEATONCE')
	show(playfire, text.to_upper().replace('J', 'I'))
	show(alnum, text.to_upper())
}
