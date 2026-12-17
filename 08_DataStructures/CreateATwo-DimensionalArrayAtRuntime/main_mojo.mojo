# Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    var rows = 4
    var cols = 5
    var array = List[List[Int]]()
    for _ in range(rows):
        var row = List[Int]()
        for _ in range(cols):
            row.append(0)
        array.append(row^)

    for i in range(rows):
        for j in range(cols):
            array[i][j] = 1 + i + j

    for i in range(rows):
        var line = String("[ ")
        for j in range(cols):
            if j > 0:
                line += ", "
            line += String(array[i][j])
        line += " ]"
        print(line)
