// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import arrays

fn sum_squares(l []int) int {
	mut sum := 0
	for x in l {
		sum += x * x
	}
	return sum
}

fn main() {
	nums := [1, 2, 3, 4, 5]
	println(sum_squares(nums))
	mut total := 0
	for s in nums.map(it * it) {
		total += s
	}
	println(total)
	println(arrays.sum(nums.map(it * it)) or { 0 })
	println(sum_squares([]int{}))
}
