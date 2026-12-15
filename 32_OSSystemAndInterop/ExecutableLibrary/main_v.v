// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.

// ---- the library ----
fn hailstone(start i64) []i64 {
	mut n := start
	mut seq := [n]
	for n > 1 {
		n = if n & 1 == 1 { 3 * n + 1 } else { n / 2 }
		seq << n
	}
	return seq
}

// The library's own demo.
fn library_main() {
	h := hailstone(27)
	println('hailstone(27) has ${h.len} elements, starts with ${h[..4]} and ends with ${h[h.len - 4..]}.')
	mut max_len := 0
	mut max_n := i64(0)
	for i in 1 .. 100000 {
		len := hailstone(i64(i)).len
		if len > max_len {
			max_len = len
			max_n = i
		}
	}
	println('Maximum length ${max_len} was found for hailstone(${max_n}) for numbers <100,000')
}

// ---- the client ----
fn main() {
	library_main()

	upto := 100000
	mut freq := map[int]int{}
	for n in 1 .. upto {
		freq[hailstone(i64(n)).len]++
	}
	mut best_len := 0
	mut best := 0
	for len, count in freq {
		if count > best {
			best = count
			best_len = len
		}
	}
	println('The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<${upto}, is ${best_len}. It occurs ${best} times.')
}
