# Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.sys import stderr
from std.time import perf_counter_ns


# ---- sequence creators; fixed-seed LCG instead of random.shuffle ----
struct Lcg(Copyable, Movable):
    var state: Int

    def __init__(out self):
        self.state = 12345

    def next(mut self) -> Int:
        self.state = (self.state * 1103515245 + 12345) & 0x7FFFFFFF
        return self.state >> 8


def ones(n: Int) -> List[Int]:
    var a = List[Int]()
    for _ in range(n):
        a.append(1)
    return a^


def ascending(n: Int) -> List[Int]:
    var a = List[Int]()
    for i in range(n):
        a.append(i + 1)
    return a^


def shuffledrange(n: Int) -> List[Int]:
    var g = Lcg()
    var a = List[Int]()
    for _ in range(n):
        a.append(1 + g.next() % (10 * n))
    return a^


# ---- sorts ----
def bubble_sort(mut a: List[Int]):
    var n = len(a)
    while n != 0:
        var n2 = 0
        for i in range(1, n):
            if a[i - 1] > a[i]:
                var t = a[i]
                a[i] = a[i - 1]
                a[i - 1] = t
                n2 = i
        n = n2


def insertion_sort(mut a: List[Int]):
    for index in range(1, len(a)):
        var value = a[index]
        var sub = index - 1
        while sub >= 0 and a[sub] > value:
            a[sub + 1] = a[sub]
            sub -= 1
        a[sub + 1] = value


# three-way partition quicksort with a pseudo-random pivot (RC: qsortranpart)
def qsortranpart(seq: List[Int], mut g: Lcg) -> List[Int]:
    if len(seq) < 2:
        return seq.copy()
    var pivot = seq[g.next() % len(seq)]
    var low = List[Int]()
    var middle = List[Int]()
    var up = List[Int]()
    for x in seq:
        if x < pivot:
            low.append(x)
        elif x == pivot:
            middle.append(x)
        else:
            up.append(x)
    var result = qsortranpart(low, g)
    result.extend(middle^)
    var right = qsortranpart(up, g)
    result.extend(right^)
    return result^


def quick_sort(mut a: List[Int]):
    var g = Lcg()
    var r = qsortranpart(a, g)
    a = r^


def radix_sort(mut a: List[Int]):
    if len(a) == 0:
        return
    var exponent = 1
    var mx = a[0]
    for v in a:
        if v > mx:
            mx = v
    while mx // exponent > 0:
        var output = List[Int]()
        for _ in range(len(a)):
            output.append(0)
        var count = List[Int]()
        for _ in range(10):
            count.append(0)
        for v in a:
            count[(v // exponent) % 10] += 1
        for i in range(1, 10):
            count[i] += count[i - 1]
        for k in range(len(a) - 1, -1, -1):
            var v = a[k]
            var t = (v // exponent) % 10
            output[count[t] - 1] = v
            count[t] -= 1
        a = output^
        exponent *= 10


def shell_sort(mut a: List[Int]):
    var gaps: List[Int] = [701, 301, 132, 57, 23, 10, 4, 1]  # Marcin Ciura's gap sequence
    for gap in gaps:
        for i in range(gap, len(a)):
            var temp = a[i]
            var j = i
            while j >= gap and a[j - gap] > temp:
                a[j] = a[j - gap]
                j -= gap
            a[j] = temp


def make(seq: Int, n: Int) -> List[Int]:
    if seq == 0:
        return ones(n)
    elif seq == 1:
        return ascending(n)
    return shuffledrange(n)


def run_sort(which: Int, mut a: List[Int]):
    if which == 0:
        bubble_sort(a)
    elif which == 1:
        insertion_sort(a)
    elif which == 2:
        quick_sort(a)
    elif which == 3:
        radix_sort(a)
    else:
        shell_sort(a)


def main() raises:
    var lengths: List[Int] = [1, 10, 100, 300]
    var sort_titles: List[String] = ["Bubble", "Insert", "Quick", "Radix", "Shell"]
    var seq_titles: List[String] = ["All Ones", "Ascending", "Random"]
    for n in lengths:
        for s in range(3):
            for k in range(5):
                var a = make(s, n)
                var start = perf_counter_ns()
                run_sort(k, a)
                var micros = Int((perf_counter_ns() - start) // 1000)
                var ok = True
                var total = 0
                for i in range(len(a)):
                    total += a[i]
                    if i > 0 and a[i - 1] > a[i]:
                        ok = False
                var okstr = "true" if ok else "false"
                print(seq_titles[s], sort_titles[k], "n=" + String(n), "sorted=" + okstr, "sum=" + String(total))
                print("time", seq_titles[s], sort_titles[k], "n=" + String(n) + ":", micros, "us", file=stderr)
