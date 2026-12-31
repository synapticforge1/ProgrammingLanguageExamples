// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
func show(_ first: Int, _ last: Int) {
    for n in first...last {
        print(Double(n) / 9.0)
    }
}

show(1, 18)
show(56998, 57006)
