// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
fn encrypt_transposition(key int, message string) string {
	mut padded := message.replace(' ', '')
	rows := (padded.len + key - 1) / key
	for padded.len < rows * key {
		padded += 'X'
	}
	mut ciphertext := []u8{}
	for col in 0 .. key {
		for row in 0 .. rows {
			ciphertext << padded[col + row * key]
		}
	}
	return ciphertext.bytestr()
}

fn decrypt_transposition(key int, ciphertext string) string {
	rows := (ciphertext.len + key - 1) / key
	mut grid := []u8{len: ciphertext.len, init: u8(32)}
	mut idx := 0
	for col in 0 .. key {
		for row in 0 .. rows {
			index := col + row * key
			if idx < ciphertext.len {
				grid[index] = ciphertext[idx]
				idx++
			}
		}
	}
	return grid.bytestr()
}

fn main() {
	key := 4
	original := 'MEETMEATTHEPARK'
	encrypted := encrypt_transposition(key, original)
	decrypted := decrypt_transposition(key, encrypted)
	println('Key:       ${key}')
	println('Original:  ${original}')
	println('Encrypted: ${encrypted}')
	println('Decrypted: ${decrypted}')
}
