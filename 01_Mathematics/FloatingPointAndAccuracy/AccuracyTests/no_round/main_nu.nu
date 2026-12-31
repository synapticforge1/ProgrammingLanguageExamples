# Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
# Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
# Note (Nu 0.118): print shows every digit of one float, but a float inside a list or table is shown with 2 decimals (0.11).
def show [first: int, last: int] {
    for n in $first..$last {
        print ($n / 9.0)
    }
}

show 1 18
show 56998 57006
