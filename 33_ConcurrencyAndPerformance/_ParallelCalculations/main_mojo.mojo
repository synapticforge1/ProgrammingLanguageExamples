# Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Python's multiprocessing.Pool(processes=5) becomes one native POSIX thread per number (pthread_create and
# pthread_join through external_call, D80). Each thread reads its number from its own slot and writes its lowest
# factor into the neighbouring slot, so the output stays deterministic.
from std.math import sqrt
from std.memory import alloc, dealloc, Layout
from std.ffi import external_call


def lowest_factor(n: Int, start: Int = 3) -> Int:
    if n % 2 == 0:
        return 2
    var search_max = Int(sqrt(Float64(n))) + 1
    var i = start
    while i < search_max:
        if n % i == 0:
            return i
        i += 2
    return n


def prime_factors(n_in: Int, lowest_in: Int) -> List[Int]:
    var pf = List[Int]()
    var n = n_in
    var lowest = lowest_in
    while n > 1:
        pf.append(lowest)
        n //= lowest
        lowest = lowest_factor(n, max(lowest, 3))
    return pf^


# arg is the address of a two-Int slot: [number, result]
def worker(arg: Int) abi("C") -> Int:
    var slot = UnsafePointer[Int, MutAnyOrigin](unsafe_from_address=arg)
    slot[1] = lowest_factor(slot[0])
    return 0


def main() raises:
    var numbers: List[Int] = [
        112272537195293,
        112582718962171,
        112272537095293,
        115280098190773,
        115797840077099,
        1099726829285419,
    ]
    print("For these numbers:")
    for x in numbers:
        print(x)

    var n = len(numbers)
    var slots = alloc(Layout[Int](count=n * 2))
    var sp = slots.unsafe_ptr()
    var tids = alloc(Layout[UInt64](count=n))
    var tp = tids.unsafe_ptr()
    for i in range(n):
        sp[unsafe_offset=i * 2] = numbers[i]
        sp[unsafe_offset=i * 2 + 1] = 0
    for i in range(n):
        _ = external_call["pthread_create", Int32](
            Int(tp) + i * 8, 0, worker, Int(sp) + i * 16
        )
    for i in range(n):
        _ = external_call["pthread_join", Int32](tp[unsafe_offset=i], 0)

    var best_low = -1
    var best_num = -1
    for i in range(n):
        var low = sp[unsafe_offset=i * 2 + 1]
        var num = numbers[i]
        if low > best_low or (low == best_low and num > best_num):
            best_low = low
            best_num = num
    dealloc(slots^)
    dealloc(tids^)

    var all_factors = prime_factors(best_num, best_low)
    print("The one with the largest minimum prime factor is " + String(best_num) + ":")
    print("All its prime factors in order are: " + String(all_factors))
