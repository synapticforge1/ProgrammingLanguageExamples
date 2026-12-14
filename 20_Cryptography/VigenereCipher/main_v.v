// Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const key = "VIGENERECIPHER"
const text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!"

fn main() {
	encoded := vigenere(text, key, true)
	decoded := vigenere(encoded, key, false)
	println(text)
	println('Encrypted: ${encoded}')
	println('Decrypted: ${decoded}')
}

fn vigenere(str string, key string, encrypt bool) string {
	mut txt := ''
	mut chr_arr := []u8{}
	mut kidx, mut cidx := 0, 0
	if encrypt == true {
		txt = str.to_upper()
	} else {
		txt = str
	}
	for chr in txt {
		if (chr > 64 && chr < 91) == false {
			continue
		}
		if encrypt == true {
			cidx = (chr + key[kidx] - 130) % 26
		} else {
			cidx = (chr - key[kidx] + 26) % 26
		}
		chr_arr << u8(cidx + 65)
		kidx = (kidx + 1) % key.len
	}
	return chr_arr.bytestr()
}
