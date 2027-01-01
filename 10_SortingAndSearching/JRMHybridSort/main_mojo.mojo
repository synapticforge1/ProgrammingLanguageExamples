# Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
# Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's standard library has no NumPy, so engine_sort does the diff/min/max scans by hand.
# Changed (D102): the same three sorts as in the other languages: the built-in one, RADIX_ENGINE and MOJO_HYBRID.
# Timings go to stderr; shared minstd data and a sorted/sum check on stdout.
from std.sys import stderr
from std.time import perf_counter_ns


# One byte at a time, from the lowest; the values are not negative
def radix_sort(mut a: List[Int], maxi: Int):
    var n = len(a)
    var tmp = List[Int](length=n, fill=0)
    var shift = 0
    while (maxi >> shift) > 0:
        var cnt = List[Int](length=257, fill=0)
        for i in range(n):
            cnt[((a[i] >> shift) & 255) + 1] += 1
        for i in range(256):
            cnt[i + 1] += cnt[i]
        for i in range(n):
            var d = (a[i] >> shift) & 255
            tmp[cnt[d]] = a[i]
            cnt[d] += 1
        swap(a, tmp)
        shift += 8


def engine_sort(arr: List[Int]) -> List[Int]:
    var data = arr.copy()
    var n = len(data)
    # Vectorized Uber-Scan, done by hand
    var asc = True
    var desc = True
    var mini = data[0]
    var maxi = data[0]
    for i in range(1, n):
        var d = data[i] - data[i - 1]
        if d < 0:
            asc = False
        if d > 0:
            desc = False
        if data[i] < mini:
            mini = data[i]
        if data[i] > maxi:
            maxi = data[i]
    if asc:
        return data^
    if desc:
        var rev = List[Int](capacity=n)
        for i in range(n - 1, -1, -1):
            rev.append(data[i])
        return rev^
    if mini == maxi:
        return data^
    # Decision logic: radix sort for a small range of values, else the built-in sort
    var data_range = maxi - mini
    if data_range < len(data) * 5 and mini >= 0:
        radix_sort(data, maxi)
    else:
        sort(data)
    return data^


def mojo_hybrid_sort(arr: List[Int]) -> List[Int]:
    var n = len(arr)
    # 1. Size Threshold
    if n < 10000:
        var c = arr.copy()
        sort(c)
        return c^
    # 2. HEURISTIC LITE-SCAN: first, middle and last
    var a = arr[0]
    var m = arr[n // 2]
    var z = arr[n - 1]
    var is_structured = (a <= m and m <= z) or (a >= m and m >= z)
    # 3. THE DECISION
    if is_structured:
        var c = arr.copy()
        sort(c)
        return c^
    return engine_sort(arr)


# Park-Miller "minstd" data, the same in every language: state starts at 1 for each size.
def minstd_data(size: Int) -> List[Int]:
    var state = 1
    var out = List[Int](capacity=size)
    for _ in range(size):
        state = state * 48271 % 2147483647
        out.append(state % (size + 1))
    return out^


def pad(s: String, w: Int) -> String:
    var r = s
    while r.byte_length() < w:
        r += " "
    return r^


def lpad(s: String, w: Int) -> String:
    var r = s
    while r.byte_length() < w:
        r = " " + r
    return r^


def fixed4(x: Float64) -> String:
    var v = Int(x * 10000.0 + 0.5)
    var frac = String(v % 10000)
    while frac.byte_length() < 4:
        frac = "0" + frac
    return String(v // 10000) + "." + frac


def main() raises:
    var sizes: List[Int] = [1000, 10000, 100000, 1000000]
    var scenarios: List[String] = ["ones", "ascending", "random", "descending"]
    var names: List[String] = ["sort_builtin", "RADIX_ENGINE", "MOJO_HYBRID"]

    var hdr = pad("Algorithm", 20) + " "
    for s in sizes:
        hdr += pad(String(s), 10) + " "
    print(hdr, file=stderr)

    for scene in scenarios:
        print("\n--- Data: " + scene + " ---", file=stderr)
        var first = List[List[Int]]()
        var agree: List[Bool] = [True, True, True, True]
        for ai in range(3):
            var row = pad(names[ai], 20)
            for si in range(4):
                var size = sizes[si]
                var test_data = List[Int](capacity=size)
                if scene == "ones":
                    for _ in range(size):
                        test_data.append(1)
                elif scene == "ascending":
                    for i in range(size):
                        test_data.append(i)
                elif scene == "descending":
                    for i in range(size, 0, -1):
                        test_data.append(i)
                else:
                    test_data = minstd_data(size)

                var start = perf_counter_ns()
                var result: List[Int]
                if ai == 0:
                    result = test_data.copy()
                    sort(result)
                elif ai == 1:
                    result = engine_sort(test_data)
                else:
                    result = mojo_hybrid_sort(test_data)
                var end = perf_counter_ns()

                var good = True
                for i in range(1, size):
                    if result[i] < result[i - 1]:
                        good = False
                        break
                if ai == 0:
                    first.append(result.copy())
                else:
                    good = good and result == first[si]
                agree[si] = agree[si] and good
                row += pad(fixed4(Float64(end - start) / 1e9), 11)
            print(row, file=stderr)

        for si in range(4):
            var size = sizes[si]
            if not agree[si]:
                print("MISMATCH in", scene, size)
                raise Error("mismatch")
            var total = 0
            for v in first[si]:
                total += v
            print(pad(scene, 10) + " " + lpad(String(size), 7) + ": sorted, sum " + String(total) + ", min " + String(first[si][0]) + ", max " + String(first[si][size - 1]))
    print("All sorts agree.")
