// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn encode(input string) []int {
	mut table := 'abcdefghijklmnopqrstuvwxyz'.bytes()
	mut out := []int{}
	for ch in input.bytes() {
		idx := table.index(ch)
		out << idx
		table.delete(idx)
		table.prepend(ch)
	}
	return out
}

fn decode(indices []int) string {
	mut table := 'abcdefghijklmnopqrstuvwxyz'.bytes()
	mut out := []u8{}
	for idx in indices {
		ch := table[idx]
		out << ch
		table.delete(idx)
		table.prepend(ch)
	}
	return out.bytestr()
}

fn main() {
	for s in ['broood', 'bananaaa', 'hiphophiphop'] {
		enc := encode(s)
		dec := decode(enc)
		println("${' '.repeat(12 - s.len)}'${s}' encodes to [${enc.map(it.str()).join(', ')}], decodes back to '${dec}'")
		assert dec == s
	}
}
