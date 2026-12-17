# Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import log


def get_digit(num: Int, base: Int, digit_num: Int) -> Int:
    # pulls the selected digit
    var p = 1
    for _ in range(digit_num):
        p *= base
    return (num // p) % base


def split(a_list: List[Int], base: Int, digit_num: Int) -> List[List[Int]]:
    # create a list of empty lists to hold the split by digit
    var buckets = List[List[Int]]()
    for _ in range(base):
        buckets.append(List[Int]())
    for num in a_list:
        buckets[get_digit(num, base, digit_num)].append(num)
    return buckets^


def merge(a_list: List[List[Int]]) -> List[Int]:
    # concatenate the lists back in order for the next step
    var new_list = List[Int]()
    for sublist in a_list:
        for x in sublist:
            new_list.append(x)
    return new_list^


def max_abs(a_list: List[Int]) -> Int:
    var m = 0
    for num in a_list:
        var a = num if num >= 0 else -num
        if a > m:
            m = a
    return m


def split_by_sign(a_list: List[Int]) -> List[List[Int]]:
    # negative values go to the first bucket, non-negative ones into the second
    var buckets = List[List[Int]]()
    buckets.append(List[Int]())
    buckets.append(List[Int]())
    for num in a_list:
        if num < 0:
            buckets[0].append(num)
        else:
            buckets[1].append(num)
    return buckets^


def radix_sort(a_list: List[Int], base: Int) -> List[Int]:
    # there are as many passes as there are digits in the longest number
    var passes = Int(round(log(Float64(max_abs(a_list))) / log(Float64(base)))) + 1
    var new_list = a_list.copy()
    for digit_num in range(passes):
        new_list = merge(split(new_list, base, digit_num))
    return merge(split_by_sign(new_list))


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    print(" ".join(radix_sort(a, 10)))
