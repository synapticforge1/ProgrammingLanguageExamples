# Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0.
# A float or int base uses **; a Decimal base raises on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.


def decimal_pow(base: Float64, exponent: Int) raises -> String:
    if base == 0.0 and exponent == 0:
        raise Error("InvalidOperation")
    return "0"


def pad_left(s: String, n: Int) -> String:
    var out = String("")
    for _ in range(n - s.byte_length()):
        out += " "
    return out + s


def pad_right(s: String, n: Int) -> String:
    var out = s
    for _ in range(n - s.byte_length()):
        out += " "
    return out


def main():
    var label: List[String] = ["0", "0.0", "0", "0", "-0.0", "-0.0"]
    var decimal: List[Bool] = [False, False, True, False, False, True]
    var value: List[Float64] = [0.0, 0.0, 0.0, 0.0, -0.0, -0.0]
    for i in range(6):
        for j in range(6):
            var ans: String
            try:
                if decimal[i]:
                    ans = decimal_pow(value[i], Int(value[j]))
                else:
                    ans = String(value[i] ** value[j])
            except:
                ans = "<Exception raised>"
            print(pad_left(label[i], 5) + " ** " + pad_right(label[j], 5) + " =   " + ans)
