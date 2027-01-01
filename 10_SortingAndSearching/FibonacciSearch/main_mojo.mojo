# Original example from this collection (not a Rosetta Code task): Fibonacci search
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def fibonacci_search(lys: List[Int], val: Int) -> Int:
    var fib_m_minus_2 = 0
    var fib_m_minus_1 = 1
    var fib_m = fib_m_minus_1 + fib_m_minus_2
    while fib_m < len(lys):
        fib_m_minus_2 = fib_m_minus_1
        fib_m_minus_1 = fib_m
        fib_m = fib_m_minus_1 + fib_m_minus_2
    var index = -1
    while fib_m > 1:
        var i = min(index + fib_m_minus_2, len(lys) - 1)
        if lys[i] < val:
            fib_m = fib_m_minus_1
            fib_m_minus_1 = fib_m_minus_2
            fib_m_minus_2 = fib_m - fib_m_minus_1
            index = i
        elif lys[i] > val:
            fib_m = fib_m_minus_2
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2
            fib_m_minus_2 = fib_m - fib_m_minus_1
        else:
            return i
    if fib_m_minus_1 != 0 and index < len(lys) - 1 and lys[index + 1] == val:
        return index + 1
    return -1


def show(lys: List[Int], val: Int):
    var index = fibonacci_search(lys, val)
    if index >= 0:
        print(t"{val}: index {index}")
    else:
        print(t"{val}: not in the list")


def main() raises:
    var numbers: List[Int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
    print(numbers)
    for val in [6, 1, 11, 0, 12]:
        show(numbers, val)

    var primes: List[Int] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
    print(primes)
    for val in [2, 3, 13, 29, 31, 1, 12, 40]:
        show(primes, val)
