# Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def concatenate_arrays(x: List[Int], y: List[Int]) -> List[Int]:
    var result = x.copy()
    result.extend(y.copy())
    return result^


def show(xs: List[Int]) -> String:
    var s = String("[")
    for i in range(len(xs)):
        if i > 0:
            s += ", "
        s += String(xs[i])
    s += "]"
    return s


def main():
    var a_vec: List[Int] = [1, 2, 3, 4, 5]
    var b_vec: List[Int] = [6, 6, 6, 6, 6]
    var c_vec = concatenate_arrays(a_vec, b_vec)
    print(show(a_vec), "~", show(b_vec), "=>", show(c_vec))
