// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// V has no nested named functions, but closures give the same semantics: make_list is the outer function; it
// defines the counter and receives the separator, and the inner make_item closure captures both. The RC code
// printed two lists and added a space after the separator; this keeps one list with the separator ". ".
fn make_list(separator string) []string {
	mut counter := 0
	mut items := []string{}
	make_item := fn [mut counter, separator] (text string) string {
		counter++
		return '${counter}${separator}${text}'
	}
	items << make_item('first')
	items << make_item('second')
	items << make_item('third')
	return items
}

fn main() {
	for line in make_list('. ') {
		println(line)
	}
}
