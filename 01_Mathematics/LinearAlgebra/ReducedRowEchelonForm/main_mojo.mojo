# Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def to_reduced_row_echelon_form(mut M: List[List[Float64]]):
    if len(M) == 0:
        return
    var lead = 0
    var row_count = len(M)
    var column_count = len(M[0])
    for r in range(row_count):
        if lead >= column_count:
            return
        var i = r
        while M[i][lead] == 0:
            i += 1
            if i == row_count:
                i = r
                lead += 1
                if column_count == lead:
                    return
        var t = M[i].copy()
        M[i] = M[r].copy()
        M[r] = t^
        var lv = M[r][lead]
        for j in range(column_count):
            M[r][j] = M[r][j] / lv
        for k in range(row_count):
            if k != r:
                lv = M[k][lead]
                for j in range(column_count):
                    M[k][j] = M[k][j] - lv * M[r][j]
        lead += 1


def main():
    var mtx: List[List[Float64]] = [
        [1.0, 2.0, -1.0, -4.0],
        [2.0, 3.0, -1.0, -11.0],
        [-2.0, 0.0, -3.0, 22.0],
    ]
    to_reduced_row_echelon_form(mtx)
    # a Float64 prints in the shortest form like Python (1.0, -0.0, -8.0)
    for rw in mtx:
        var parts: List[String] = []
        for v in rw:
            parts.append(String(v))
        print("[" + ", ".join(parts) + "]")
