# Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def range_func(start: int, end: int = None) -> list[int]:
    if end is None:
        end = start
        start = 0
    return list(range(start, end))

def matrix_mul(m1: list[list[int]], m2: list[list[int]]) -> list[list[int]]:
    return [
        [
            sum(row[k] * m2[k][col_idx] for k in range(len(row)))
            for col_idx in range(len(m2[0]))
        ]
        for row in m1
    ]

def identity(size: int) -> list[list[int]]:
    return [[1 if i == j else 0 for j in range(size)] for i in range(size)]

def matrix_exp(m: list[list[int]], pow_val: int) -> list[list[int]]:
    if pow_val < 0:
        raise ValueError("Only non-negative, integer powers allowed")
    
    accumulator = identity(len(m))
    for _ in range(pow_val):
        accumulator = matrix_mul(accumulator, m)
    return accumulator

def print_table(data: list[list[int]]) -> None:
    for row in data:
        print(" ".join(f"{cell:>5}" for cell in row))

# Main execution
m = [[3, 2], [2, 1]]
for i in range(11):
    print(f"\n{i}:")
    print_table(matrix_exp(m, i))