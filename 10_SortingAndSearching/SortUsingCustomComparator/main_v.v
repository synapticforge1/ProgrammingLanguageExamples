// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
	mut strings := ['Here', 'are', 'some', 'sample', 'strings', 'to', 'be', 'sorted']
	// descending length, then ascending case-insensitive order
	strings.sort_with_compare(fn (a &string, b &string) int {
		if a.len != b.len {
			return b.len - a.len
		}
		la := a.to_lower()
		lb := b.to_lower()
		if la < lb {
			return -1
		}
		if la > lb {
			return 1
		}
		return 0
	})
	println(strings.join(' '))
}
