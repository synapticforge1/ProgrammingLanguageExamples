# Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
# Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def show(first: Int, last: Int):
    # Note (Mojo 1.2.0): number literals are worked out exactly when compiling, so print(0.1 + 0.2) gives 0.3. The
    # division here uses Float64 variables.
    var divisor = Float64(9.0)
    for n in range(first, last + 1):
        print(Float64(n) / divisor)


def main():
    show(1, 18)
    show(56998, 57006)
