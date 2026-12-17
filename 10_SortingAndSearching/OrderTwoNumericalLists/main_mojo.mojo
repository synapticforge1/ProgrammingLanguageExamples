# Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def compare_lists(list1: List[Int], list2: List[Int]) -> Int:
    for i in range(len(list1)):
        if len(list2) == i:
            return 1
        if list1[i] < list2[i]:
            return -1
        if list1[i] > list2[i]:
            return 1
    if len(list1) == len(list2):
        return 0
    return -1


def main() raises:
    var lists: List[List[Int]] = [
        [1, 2, 3, 4, 5],
        [1, 2, 1, 5, 2, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 5, 2],
        [1, 2, 1, 3, 2],
        [1, 2, 0, 4, 4, 0, 0, 0],
        [1, 2, 0, 4, 4, 1, 0, 0],
    ]

    for i in range(len(lists)):
        print("list" + String(i + 1) + " : " + String(lists[i]))

    print()

    for i in range(len(lists) - 1):
        var result = compare_lists(lists[i], lists[i + 1])
        var s = "True" if result > 0 else "False"
        print("list" + String(i + 1) + " > list" + String(i + 2) + " = " + s)
