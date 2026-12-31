// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
fn show(first int, last int) {
	for n in first .. last + 1 {
		println(f64(n) / 9.0)
	}
}

fn main() {
	show(1, 18)
	show(56998, 57006)
}
