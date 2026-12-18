# Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Differs from Python (D73): Mojo is statically typed, so a variable keeps its type and example1 cannot be rebound from
# an integer to a string. The program declares a second variable (example1_text) for the "goodbye" step instead.

def main():
    # var declares a variable; the type is inferred from the value or written as an annotation.
    var example1 = 3  # Int
    var example2: Float64 = 3.0
    var example3: Bool = True
    var example4 = String("hello")
    print(example1, example2, example3, example4)

    # A declaration may come first and the value later, but each name is declared once per scope.
    var example1_text: String
    example1_text = "goodbye"
    print(example1_text, example2, example3, example4)

    # Assignment of the same type is allowed: this changes the value, not the type.
    example1 = 4
    comptime answer = 40 + 2  # a compile-time constant (snake_case, not UPPER_CASE)
    _ = example1 + answer
