// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import math.big

fn show(label string, value string) {
	println('${label:-24s} ${value}')
}

fn main() {
	pt := 'Rosetta Code!'
	show('message', pt)
	show('hex data', "b'${pt.bytes().hex()}'")

	// a key set big enough to hold 16 bytes of plain text in
	// a single block (to simplify the example) and also big enough
	// to demonstrate efficiency of modular exponentiation.
	n := big.integer_from_string('9516311845790656153499716760847001433441357')!
	e := big.integer_from_string('65537')!
	d := big.integer_from_string('5617843187844953170308463622230283376298685')!

	mut ptn := big.zero_int
	// convert plain text to a number
	for b in pt.bytes() {
		bb := big.integer_from_i64(i64(b))
		ptn = ptn.left_shift(8).bitwise_or(bb)
	}
	if ptn >= n {
		println('Plain text message too long')
		return
	}
	show('plain text integer', ptn.str())

	// encode a single number
	etn := ptn.big_mod_pow(e, n)!
	show('encrypted text integer', etn.str())

	// decode a single number
	mut dtn := etn.big_mod_pow(d, n)!
	show('decrypted text integer', dtn.str())

	// convert number to text
	mut db := [16]u8{}
	mut dx := 16
	bff := big.integer_from_int(0xff)
	for dtn.bit_len() > 0 {
		dx--
		bb := dtn.bitwise_and(bff)
		db[dx] = u8(i64(bb.int()))
		dtn = dtn.right_shift(8)
	}
	show('message', db[dx..].bytestr())
}
