# Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Python uses a set for the indices; here a List with duplicates removed first gives the same effect.


def sort_disjoint_sublist(mut data: List[Int], indices: List[Int]):
    var idx: List[Int] = []
    for i in indices:
        if i not in idx:
            idx.append(i)
    sort(idx)
    var values: List[Int] = []
    for i in idx:
        values.append(data[i])
    sort(values)
    for k in range(len(idx)):
        data[idx[k]] = values[k]


def main():
    var d: List[Int] = [7, 6, 5, 4, 3, 2, 1, 0]
    var i: List[Int] = [6, 1, 7]
    sort_disjoint_sublist(d, i)
    print(d)
