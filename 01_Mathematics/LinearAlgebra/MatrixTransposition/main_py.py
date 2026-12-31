# Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def transpose(m):
    if not m or not m[0]:
        return []

    # Explicitly mapping over columns then rows
    # This matches the (0..col_count) logic in Rust/TS
    col_count = len(m[0])
    row_count = len(m)
    
    return [
        [m[row][col] for row in range(row_count)]
        for col in range(col_count)
    ]

def print_matrix(label, matrix):
    print(f"{label}:")
    if not matrix:
        print("  []")
        return
    for row in matrix:
        print(f"  {row}")
    print()  # Final newline for spacing

if __name__ == '__main__':
    # Standard List of Lists
    lls = [
        [1, 2, 3],
        [4, 5, 6],
        [7, 8, 9]
    ]

    print_matrix("Original", lls)
    
    result = transpose(lls)
    print_matrix("Transposed", result)