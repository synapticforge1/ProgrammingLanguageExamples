# Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no itertools.permutations, so the permutations of floors 1..5 are generated recursively, in the same order.


def search(mut used: List[Bool], mut perm: List[Int]) -> Bool:
    if len(perm) == 5:
        var b = perm[0]
        var c = perm[1]
        var f = perm[2]
        var m = perm[3]
        var s = perm[4]
        if (
            b != 5
            and c != 1
            and f != 1
            and f != 5
            and c < m
            and abs(s - f) > 1
            and abs(c - f) > 1
        ):
            return True
        return False
    for floor in range(1, 6):
        if used[floor]:
            continue
        used[floor] = True
        perm.append(floor)
        if search(used, perm):
            return True
        _ = perm.pop()
        used[floor] = False
    return False


def main():
    var names: List[String] = ["Baker", "Cooper", "Fletcher", "Miller", "Smith"]
    var used: List[Bool] = [False, False, False, False, False, False]
    var perm: List[Int] = []
    if search(used, perm):
        for i in range(5):
            print(names[i], perm[i])
    else:
        print("No solution found.")
