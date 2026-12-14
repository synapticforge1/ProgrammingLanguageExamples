// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
type Mode = int

const encrypt = Mode(0)
const decrypt = Mode(1)

const l_alphabet = 'HXUCZVAMDSLKPEFJRIGTWOBNYQ'
const r_alphabet = 'PTLNBQDEOYSFAVZKGJRIHWXUMC'

fn chao(text string, mode Mode, show_steps bool) string {
	len := text.len
	if text.bytes().len != len {
		println('Text contains non-ASCII characters')
		return ''
	}
	mut left := l_alphabet
	mut right := r_alphabet
	mut e_text := []u8{len: len}
	mut temp := []u8{len: 26}

	if show_steps {
		println('======================================================')
		println('          left:                     right: ')
		println('======================================================')
		println('${left} ${right}\n')
	}
	for i in 0 .. len {
		mut index := 0
		if mode == encrypt {
			index = right.index_u8(text[i])
			e_text[i] = left[index]
		} else {
			index = left.index_u8(text[i])
			e_text[i] = right[index]
		}

		// permute left
		for j in index .. 26 {
			temp[j - index] = left[j]
		}
		for j in 0 .. index {
			temp[26 - index + j] = left[j]
		}
		mut store := temp[1]
		for j in 2 .. 14 {
			temp[j - 1] = temp[j]
		}
		temp[13] = store
		left = temp.bytestr()

		// permute right

		for j in index .. 26 {
			temp[j - index] = right[j]
		}
		for j in 0 .. index {
			temp[26 - index + j] = right[j]
		}
		store = temp[0]
		for j in 1 .. 26 {
			temp[j - 1] = temp[j]
		}
		temp[25] = store
		store = temp[2]
		for j in 3 .. 14 {
			temp[j - 1] = temp[j]
		}
		temp[13] = store
		right = temp.bytestr()

		if show_steps {
			println('${left} ${right}')
		}
	}

	return e_text.bytestr()
}

fn main() {
	plain_text := 'WELLDONEISBETTERTHANWELLSAID'
	println('L: ${l_alphabet}')
	println('R: ${r_alphabet}')
	println('I: ${plain_text}')
	cipher_text := chao(plain_text, encrypt, false)
	println('O: ${cipher_text}\n')
	chao(plain_text, encrypt, true)
	plain_text2 := chao(cipher_text, decrypt, false)
	println('\nD: ${plain_text2}')
}
