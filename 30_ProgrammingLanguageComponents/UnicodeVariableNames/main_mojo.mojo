# Rosetta Code: Unicode variable names - https://rosettacode.org/wiki/Unicode_variable_names
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 rejects a bare non-ASCII identifier ("unexpected character"); the name is written in backticks (`Δx`), which it accepts (D73).
def main():
    var `Δx` = 1
    `Δx` += 1
    print(`Δx`)
