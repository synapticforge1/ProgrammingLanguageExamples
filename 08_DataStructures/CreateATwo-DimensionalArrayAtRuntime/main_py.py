# Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__ == "__main__":
    dim = [4, 5]  # rows, columns
    array = [[0 for _ in range(dim[1])] for _ in range(dim[0])]

    for i in range(dim[0]):
        for j in range(dim[1]):
            array[i][j] = 1 + i + j

    for row in array:
        print(f"[ {', '.join(map(str, row))} ]")
