# Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def cartesian_product(lists: List[List[Int]]) -> List[List[Int]]:
    var res: List[List[Int]] = []
    if len(lists) == 0:
        return res.copy()
    for i in lists[0]:
        res.append([i])
    for k in range(1, len(lists)):
        var tmp: List[List[Int]] = []
        for r in res:
            for el in lists[k]:
                var tmp_el = r.copy()
                tmp_el.append(el)
                tmp.append(tmp_el^)
        res = tmp^
    return res.copy()


def main() raises:
    var cases: List[List[List[Int]]] = [
        [[1, 2], [3, 4]],
        [[3, 4], [1, 2]],
        [[1, 2], []],
        [[], [1, 2]],
        [[1776, 1789], [7, 12], [4, 14, 23], [0, 1]],
        [[1, 2, 3], [30], [500, 100]],
        [[1, 2, 3], [], [500, 100]],
    ]
    for c in cases:
        var head = String("")
        for i in range(len(c)):
            if i > 0:
                head += " x "
            head += String(c[i])
        print(head)
        var prod = cartesian_product(c)
        print(prod)
        print()
