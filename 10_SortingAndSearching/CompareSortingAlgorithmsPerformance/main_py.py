# Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
# Adapted from the Rosetta Code Python solution (GFDL 1.3), updated for Python 3 and the shared test data (the RC page only has ones/shuffledrange/qsortranpart snippets; bubble, insertion, radix and shell sorts are added from the Rosetta Code Java solution). See ATTRIBUTION.md.
import random
import sys
import time

sys.setrecursionlimit(10000)


# ---- sequence creators (RC: ones, range, shuffledrange); fixed-seed LCG instead of random.shuffle ----
_state = 12345


def _next():
    global _state
    _state = (_state * 1103515245 + 12345) & 0x7FFFFFFF
    return _state >> 8


def ones(n):
    return [1] * n


def ascending(n):
    return list(range(1, n + 1))


def shuffledrange(n):
    global _state
    _state = 12345
    return [1 + _next() % (10 * n) for _ in range(n)]


# ---- sorts ----
def bubble_sort(a):
    n = len(a)
    while n != 0:
        n2 = 0
        for i in range(1, n):
            if a[i - 1] > a[i]:
                a[i], a[i - 1] = a[i - 1], a[i]
                n2 = i
        n = n2


def insertion_sort(a):
    for index in range(1, len(a)):
        value = a[index]
        sub = index - 1
        while sub >= 0 and a[sub] > value:
            a[sub + 1] = a[sub]
            sub -= 1
        a[sub + 1] = value


# RC: partition / qsortranpart (random pivot, three-way split)
def partition(seq, pivot):
    low, middle, up = [], [], []
    for x in seq:
        if x < pivot:
            low.append(x)
        elif x == pivot:
            middle.append(x)
        else:
            up.append(x)
    return low, middle, up


def qsortranpart(seq):
    size = len(seq)
    if size < 2:
        return seq
    low, middle, up = partition(seq, random.choice(seq))
    return qsortranpart(low) + middle + qsortranpart(up)


def quick_sort(a):
    a[:] = qsortranpart(a)


def radix_sort(a):
    if not a:
        return
    exponent = 1
    mx = max(a)
    while mx // exponent > 0:
        output = [0] * len(a)
        count = [0] * 10
        for v in a:
            count[(v // exponent) % 10] += 1
        for i in range(1, 10):
            count[i] += count[i - 1]
        for v in reversed(a):
            t = (v // exponent) % 10
            output[count[t] - 1] = v
            count[t] -= 1
        a[:] = output
        exponent *= 10


def shell_sort(a):
    for gap in (701, 301, 132, 57, 23, 10, 4, 1):  # Marcin Ciura's gap sequence
        for i in range(gap, len(a)):
            temp = a[i]
            j = i
            while j >= gap and a[j - gap] > temp:
                a[j] = a[j - gap]
                j -= gap
            a[j] = temp


def main():
    lengths = [1, 10, 100, 300]
    sorts = [("Bubble", bubble_sort), ("Insert", insertion_sort), ("Quick", quick_sort),
             ("Radix", radix_sort), ("Shell", shell_sort)]
    sequences = [("All Ones", ones), ("Ascending", ascending), ("Random", shuffledrange)]
    for n in lengths:
        for seq_title, make in sequences:
            for sort_title, sort in sorts:
                a = make(n)
                start = time.perf_counter()
                sort(a)
                micros = int((time.perf_counter() - start) * 1e6)
                ok = all(a[i - 1] <= a[i] for i in range(1, len(a)))
                print(f"{seq_title} {sort_title} n={n} sorted={'true' if ok else 'false'} sum={sum(a)}")
                print(f"time {seq_title} {sort_title} n={n}: {micros} us", file=sys.stderr)


if __name__ == "__main__":
    main()
