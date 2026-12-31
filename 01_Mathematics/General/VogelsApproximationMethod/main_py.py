# Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import sys

supply = [50, 60, 50, 50]
demand = [30, 20, 70, 30, 60]

costs = [
    [16, 16, 13, 22, 17],
    [14, 14, 13, 19, 15],
    [19, 19, 20, 23, 50],
    [50, 12, 50, 15, 11]
]

n_rows = len(supply)
n_cols = len(demand)

row_done = [False] * n_rows
col_done = [False] * n_cols
results = [[0 for _ in range(n_cols)] for _ in range(n_rows)]

def next_cell():
    res1 = max_penalty(n_rows, n_cols, True)
    res2 = max_penalty(n_cols, n_rows, False)
    if res1[3] == res2[3]:
        return res1 if res1[2] < res2[2] else res2
    return res2 if res1[3] > res2[3] else res1

def diff(j, length, is_row):
    min1 = sys.maxsize
    min2 = min1
    min_p = -1
    for i in range(length):
        done = col_done[i] if is_row else row_done[i]
        if done:
            continue
        c = costs[j][i] if is_row else costs[i][j]
        if c < min1:
            min2 = min1
            min1 = c
            min_p = i
        elif c < min2:
            min2 = c
    return [min2 - min1, min1, min_p]

def max_penalty(len1, len2, is_row):
    md = -sys.maxsize
    pc = -1
    pm = -1
    mc = -1
    for i in range(len1):
        done = row_done[i] if is_row else col_done[i]
        if done:
            continue
        res = diff(i, len2, is_row)
        if res[0] > md:
            md = res[0]  # max diff
            pm = i       # pos of max diff
            mc = res[1]  # min cost
            pc = res[2]  # pos of min cost
    return [pm, pc, mc, md] if is_row else [pc, pm, mc, md]

def main():
    supply_left = sum(supply)
    total_cost = 0
    while supply_left > 0:
        cell = next_cell()
        r, c = cell[0], cell[1]
        q = min(demand[c], supply[r])
        demand[c] -= q
        if demand[c] == 0:
            col_done[c] = True
        supply[r] -= q
        if supply[r] == 0:
            row_done[r] = True
        results[r][c] = q
        supply_left -= q
        total_cost += q * costs[r][c]

    print("    A   B   C   D   E")
    for i, result in enumerate(results):
        print(chr(ord('W') + i), end='')
        for item in result:
            print(f"  {item:2d}", end='')
        print()
    print(f"\nTotal Cost = {total_cost}")

if __name__ == "__main__":
    main()

