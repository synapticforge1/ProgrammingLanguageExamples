// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn water_collected(tower []int) int {
	n := tower.len
	mut highest_left := []int{len: n}
	mut highest_right := []int{len: n}
	for i in 1 .. n {
		highest_left[i] = if highest_left[i - 1] > tower[i - 1] { highest_left[i - 1] } else { tower[i - 1] }
	}
	for i := n - 2; i >= 0; i-- {
		highest_right[i] = if highest_right[i + 1] > tower[i + 1] { highest_right[i + 1] } else { tower[i + 1] }
	}
	mut water_level := []int{len: n}
	mut total := 0
	for i in 0 .. n {
		lo := if highest_left[i] < highest_right[i] { highest_left[i] } else { highest_right[i] }
		w := lo - tower[i]
		water_level[i] = if w > 0 { w } else { 0 }
		total += water_level[i]
	}
	println('highest_left:   ${highest_left}')
	println('highest_right:  ${highest_right}')
	println('water_level:    ${water_level}')
	println('tower_level:    ${tower}')
	println('total_water:    ${total}')
	println('')
	return total
}

fn main() {
	towers := [
		[1, 5, 3, 7, 2],
		[5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
		[2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
		[5, 5, 5, 5],
		[5, 6, 7, 8],
		[8, 7, 7, 6],
		[6, 7, 10, 7, 6],
	]
	for t in towers {
		water_collected(t)
	}
}
