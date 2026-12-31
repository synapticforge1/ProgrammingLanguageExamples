// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
	numbers := [1, 2, 3, 4]
	mut total := 0
	mut product := 1
	for i in numbers {
		total += i
		product *= i
	}
	println(total)
	println(product)
}
