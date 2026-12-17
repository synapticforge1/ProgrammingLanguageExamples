# Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Difference from main_py.py: the pivot is the middle element, not a random one (the result does not depend on it).

def partition(mut vector: List[Int], left: Int, right: Int, pivot_index: Int) -> Int:
    var pivot_value = vector[pivot_index]
    var t = vector[pivot_index]
    vector[pivot_index] = vector[right]
    vector[right] = t
    var store_index = left
    for i in range(left, right):
        if vector[i] < pivot_value:
            var u = vector[store_index]
            vector[store_index] = vector[i]
            vector[i] = u
            store_index += 1
    var w = vector[right]
    vector[right] = vector[store_index]
    vector[store_index] = w
    return store_index

def select(mut vector: List[Int], k0: Int) -> Int:
    var k = k0
    var left = 0
    var right = len(vector) - 1
    while True:
        var pivot_index = (left + right) // 2
        var pivot_new_index = partition(vector, left, right, pivot_index)
        var pivot_dist = pivot_new_index - left
        if pivot_dist == k:
            return vector[pivot_new_index]
        elif k < pivot_dist:
            right = pivot_new_index - 1
        else:
            k -= pivot_dist + 1
            left = pivot_new_index + 1

def main():
    var v: List[Int] = [9, 8, 7, 6, 5, 0, 1, 2, 3, 4]
    var out = List[Int]()
    for i in range(10):
        out.append(select(v, i))
    print(out)
