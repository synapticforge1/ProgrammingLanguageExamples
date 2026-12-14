// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC version always wrote four octets (least significant group first); this one writes as many as the number needs.
fn vlq_encode(n u32) []u8 {
	mut bytes := []u8{}
	mut rest := n
	for {
		b := u8(rest & 0x7f)
		rest >>= 7
		if rest == 0 {
			bytes << b // cleared on last byte
			break
		}
		bytes << (b | 0x80)
	}
	return bytes
}

fn vlq_decode(bytes []u8) u32 {
	mut n := u32(0)
	for i, b in bytes {
		n |= u32(b & 0x7f) << u32(7 * i)
	}
	return n
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
fn octet_bits(b u8) string {
	mut s := ''
	for k := 7; k >= 0; k-- {
		s += if (b >> u8(k)) & 1 == 1 { '1' } else { '0' }
	}
	return s
}

fn bin_string(x u32) string {
	mut n := 1
	for n < 4 && (x >> u32(8 * n)) != 0 {
		n++
	}
	mut parts := []string{}
	for i := n - 1; i >= 0; i-- {
		parts << octet_bits(u8((x >> u32(8 * i)) & 255))
	}
	return parts.join('_')
}

// The encoder writes the least significant group first with the flag on all but the last octet; the shared
// output shows the most significant group first with the flag on all but the first, i.e. the octets reversed.
fn vlq_string(bytes []u8) string {
	mut parts := []string{}
	for i := bytes.len - 1; i >= 0; i-- {
		parts << octet_bits(bytes[i])
	}
	return parts.join('_')
}

fn main() {
	values := [u32(254), 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff]
	for x in values {
		encoded := vlq_encode(x)
		decoded := vlq_decode(encoded)
		println('int: ${x:7} bin: ${bin_string(x):26} vlq: ${vlq_string(encoded):35} vlq->int: ${decoded:7}')
	}
}
