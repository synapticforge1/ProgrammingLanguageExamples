// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const (
	printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#\$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c"
	text      = "A simple example."
)

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
fn minstd_shuffle(s string) string {
	mut chars := s.bytes()
	mut state := u64(1)
	for i := chars.len - 1; i > 0; i-- {
		state = state * 48271 % 2147483647
		j := int(state % u64(i + 1))
		chars[i], chars[j] = chars[j], chars[i]
	}
	return chars.bytestr()
}

fn encode(str string, key string) string {
	mut chr_arr := []u8{}
	for chr in str {
		chr_arr << key[printable.index_u8(chr)]
	}
	return chr_arr.bytestr()
}

fn decode(str string, key string) string {
	mut chr_arr := []u8{}
	for chr in str {
		chr_arr << printable[key.index_u8(chr)]
	}
	return chr_arr.bytestr()
}

fn main() {
	key := minstd_shuffle(printable)
	encoded := encode(text, key)
	print('The original is: ' + text + '\n')
	print('Encoding it with the key: ' + key + '\n')
	print('Gives: ' + encoded + '\n')
	print('Decoding it by the same key gives: ' + decode(encoded, key) + '\n')
}
