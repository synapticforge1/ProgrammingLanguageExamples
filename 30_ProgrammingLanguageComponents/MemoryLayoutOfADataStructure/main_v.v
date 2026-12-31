// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), with the RS-232 pin word added. See ATTRIBUTION.md.
// Memory layout of a data structure, in V.
// How a struct sits in memory: field sizes, alignment padding,
// and total size via sizeof, plus the address distance between
// consecutive fields. V follows C-like layout for structs; the
// packed attribute removes padding. Demonstrated on a struct
// mixing bool, i64, int and f32 - and repeated on the same
// struct packed, so the padding cost is visible, not asserted.

struct Mixed {
	flag  bool
	big   i64
	count int
	ratio f32
}

@[packed]
struct MixedPacked {
	flag  bool
	big   i64
	count int
	ratio f32
}

fn main() {
	// Note (V 0.5.3 and later): int is 64 bits wide (it was 32), so the struct is larger than in older versions.
	println('sizeof(bool) = ${sizeof(bool)}, sizeof(i64) = ${sizeof(i64)}, sizeof(int) = ${sizeof(int)}, sizeof(f32) = ${sizeof(f32)}')
	println('sizeof(Mixed) = ${sizeof(Mixed)} (fields sum to ${sizeof(bool) + sizeof(i64) + sizeof(int) + sizeof(f32)}; the rest is alignment padding)')
	println('sizeof(MixedPacked) = ${sizeof(MixedPacked)} with @[packed]')
	m := Mixed{
		flag: true
		big: 10000000000
		count: 7
		ratio: 1.25
	}
	base := voidptr(&m)
	println('field addresses relative to the struct start, in bytes:')
	println('  flag  at ${i64(voidptr(&m.flag)) - i64(base)}')
	println('  big   at ${i64(voidptr(&m.big)) - i64(base)} (aligned to 8, so bytes 1..7 are padding)')
	println('  count at ${i64(voidptr(&m.count)) - i64(base)}')
	println('  ratio at ${i64(voidptr(&m.ratio)) - i64(base)}')
	arr := [Mixed{}, Mixed{}, Mixed{}]
	println('an array of 3 Mixed spans ${i64(voidptr(&arr[1])) - i64(voidptr(&arr[0]))} bytes per element')

	// The RS-232 9-pin plug: V has no bit fields, so one bit per pin in a u16 (CD, TD and RI set).
	mut word := u16(0)
	word |= u16(1) << 0
	word |= u16(1) << 2
	word |= u16(1) << 8
	println('RS-232 9-pin plug as a V u16 word, one bit per pin')
	println('size: ${sizeof(u16)} bytes')
	println('word: 0x${word:04x}')
}
