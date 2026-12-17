# Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def water_collected(tower: List[Int]) -> Int:
    var n = len(tower)
    var highest_left = List[Int]()
    var highest_right = List[Int]()
    var water_level = List[Int]()
    for i in range(n):
        var m = 0
        for j in range(i):
            if tower[j] > m:
                m = tower[j]
        highest_left.append(m)
    for i in range(n):
        var m = 0
        for j in range(i + 1, n):
            if tower[j] > m:
                m = tower[j]
        highest_right.append(m)
    var total = 0
    for i in range(n):
        var lvl = min(highest_left[i], highest_right[i]) - tower[i]
        if lvl < 0:
            lvl = 0
        water_level.append(lvl)
        total += lvl
    print("highest_left:  ", String(highest_left))
    print("highest_right: ", String(highest_right))
    print("water_level:   ", String(water_level))
    print("tower_level:   ", String(tower))
    print("total_water:   ", total)
    print("")
    return total


def main():
    var towers: List[List[Int]] = [
        [1, 5, 3, 7, 2],
        [5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
        [2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
        [5, 5, 5, 5],
        [5, 6, 7, 8],
        [8, 7, 7, 6],
        [6, 7, 10, 7, 6],
    ]
    for t in towers:
        _ = water_collected(t)
