# Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def shell(seq):
    inc = len(seq) // 2
    while inc:
        for i, el in enumerate(seq[inc:], inc):
            while i >= inc and seq[i - inc] > el:
                seq[i] = seq[i - inc]
                i -= inc
            seq[i] = el
        inc = 1 if inc == 2 else inc * 5 // 11


if __name__ == "__main__":
    data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(map(str, data)))
    shell(data)
    print(" ".join(map(str, data)))
