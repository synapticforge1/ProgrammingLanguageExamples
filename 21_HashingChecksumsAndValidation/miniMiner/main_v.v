// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
import crypto.sha256

fn mine(text string, difficulty string, start_nonce u64, step_by u64, limit u64) ?u64 {
	mut nonce := start_nonce
	for nonce < limit {
		// Create the input string: "Rosetta code" + nonce
		input_str := '${text}${nonce}'

		// Double SHA-256: the second hash is of the raw bytes of the first
		first_pass := sha256.sum256(input_str.bytes())
		final_hash := sha256.sum256(first_pass).hex()

		if final_hash.starts_with(difficulty) {
			return nonce
		}

		nonce += step_by
	}
	return none
}

fn main() {
	text := 'Rosetta code'
	difficulty := '000000'
	range_limit := u64(13000000)

	// PASS 1: EVEN
	println('Starting PASS 1: Even numbers only...')
	if n := mine(text, difficulty, 0, 2, range_limit) {
		println('Success! Found in Even Pass. Nonce: ${n}')
		return
	}

	// PASS 2: ODD
	println('Even Pass failed. Starting PASS 2: Odd numbers only...')
	if n := mine(text, difficulty, 1, 2, range_limit) {
		println('Success! Found in Odd Pass. Nonce: ${n}')
		return
	}

	println('No hash found within the range 0-${range_limit}')
}
