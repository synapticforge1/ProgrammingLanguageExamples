# Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def pancakesort(data):
    if len(data) <= 1:
        return data
    for size in range(len(data), 1, -1):
        maxindex = max(range(size), key=data.__getitem__)
        if maxindex+1 != size:
            # This indexed max needs moving
            if maxindex != 0:
                # Flip the max item to the left
                data[:maxindex+1] = reversed(data[:maxindex+1])
            # Flip it into its final position
            data[:size] = reversed(data[:size])


if __name__ == '__main__':
    data = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(' '.join(str(x) for x in data))
    pancakesort(data)
    print(' '.join(str(x) for x in data))
