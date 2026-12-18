# Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no runtime "undefined name": a `var x: Int` declared without a value cannot be read before it is
# assigned (the compiler rejects the program), and `del` of a name does not exist. The closest honest version
# keeps "maybe no value" in an Optional: None plays the undefined state, `name = None` plays `del name`.


def main():
    # Check to see whether a name is defined
    var name = Optional[String]()
    if name is None:
        print("name is undefined at first check")

    # Create a name, giving it a string value
    name = String("Chocolate")

    # Check to see whether the name is defined now.
    if name is None:
        print("name is undefined at second check")

    # Remove the definition of the name.
    name = None

    # Check to see whether it is defined after the explicit removal.
    if name is None:
        print("name is undefined at third check")

    # Recreate the name, giving it a value of 42 (an Optional holds one type, so the
    # name is now an Optional[Int])
    var name2 = Optional[Int](42)

    # Check to see whether the name is defined now.
    if name2 is None:
        print("name is undefined at fourth check")

    # Because most of the output is conditional, this serves as
    # a clear indicator that the program has run to completion.
    print("Done")
