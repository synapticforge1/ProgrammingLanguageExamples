# Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data (0.05 s per unit). See ATTRIBUTION.md.
from time import sleep
from threading import Timer

def sleepsort(values):
    sleepsort.result = []
    def add1(x):
        sleepsort.result.append(x)
    mx = values[0]
    for v in values:
        if mx < v: mx = v
        Timer(v * 0.05, add1, [v]).start()
    sleep((mx + 1) * 0.05)
    return sleepsort.result

if __name__ == '__main__':
    x = [3, 1, 4, 1, 5, 9, 2, 6]
    print(' '.join(map(str, x)))
    print(' '.join(map(str, sleepsort(x))))
