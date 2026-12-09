// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn bead_sort(mut a []int) {
	n := a.len
	mut mx := a[0]
	for v in a {
		if v > mx {
			mx = v
		}
	}
	mut beads := []u8{len: n * mx}
	for i in 0 .. n {
		for j in 0 .. a[i] {
			beads[i * mx + j] = 1
		}
	}
	for j in 0 .. mx {
		mut sum := 0
		for i in 0 .. n {
			sum += int(beads[i * mx + j])
			beads[i * mx + j] = 0
		}
		for i in n - sum .. n {
			beads[i * mx + j] = 1
		}
	}
	for i in 0 .. n {
		mut j := 0
		for j < mx && beads[i * mx + j] == 1 {
			j++
		}
		a[i] = j
	}
}

fn main() {
	mut x := [5, 3, 1, 7, 4, 1, 1, 20]
	println(x.map(it.str()).join(' '))
	bead_sort(mut x)
	println(x.map(it.str()).join(' '))
}
