// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn comb(pool int, need int, chosen u64, at int) {
	if pool < need + at {
		return // not enough bits left
	}
	if need == 0 {
		mut parts := []string{}
		for i in 0 .. pool {
			if chosen & (u64(1) << i) != 0 {
				parts << i.str()
			}
		}
		println(parts.join(' '))
		return
	}
	// if we choose the current item, "or" (|) the bit to mark it so.
	comb(pool, need - 1, chosen | (u64(1) << at), at + 1)
	comb(pool, need, chosen, at + 1) // or don't choose it, go to next
}

fn main() {
	comb(5, 3, 0, 0)
}
