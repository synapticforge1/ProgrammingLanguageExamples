# Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The state lives in a struct because Mojo has no global variables.

comptime big = 2147483647


struct Vogel(Copyable, Movable):
    var supply: List[Int]
    var demand: List[Int]
    var costs: List[List[Int]]
    var row_done: List[Bool]
    var col_done: List[Bool]

    def __init__(out self):
        self.supply = [50, 60, 50, 50]
        self.demand = [30, 20, 70, 30, 60]
        self.costs = [
            [16, 16, 13, 22, 17],
            [14, 14, 13, 19, 15],
            [19, 19, 20, 23, 50],
            [50, 12, 50, 15, 11],
        ]
        self.row_done = [False, False, False, False]
        self.col_done = [False, False, False, False, False]

    # penalty, lowest cost and position of the lowest cost for row or column j
    def diff(self, j: Int, length: Int, is_row: Bool) -> List[Int]:
        var min1 = big
        var min2 = big
        var min_p = -1
        for i in range(length):
            var done = self.col_done[i] if is_row else self.row_done[i]
            if done:
                continue
            var c = self.costs[j][i] if is_row else self.costs[i][j]
            if c < min1:
                min2 = min1
                min1 = c
                min_p = i
            elif c < min2:
                min2 = c
        return [min2 - min1, min1, min_p]

    def max_penalty(self, len1: Int, len2: Int, is_row: Bool) -> List[Int]:
        var md = -big - 1
        var pc = -1
        var pm = -1
        var mc = -1
        for i in range(len1):
            var done = self.row_done[i] if is_row else self.col_done[i]
            if done:
                continue
            var res = self.diff(i, len2, is_row)
            if res[0] > md:
                md = res[0]  # max diff
                pm = i  # pos of max diff
                mc = res[1]  # min cost
                pc = res[2]  # pos of min cost
        if is_row:
            return [pm, pc, mc, md]
        return [pc, pm, mc, md]

    def next_cell(self) -> List[Int]:
        var res1 = self.max_penalty(len(self.supply), len(self.demand), True)
        var res2 = self.max_penalty(len(self.demand), len(self.supply), False)
        if res1[3] == res2[3]:
            return res1^ if res1[2] < res2[2] else res2^
        return res2^ if res1[3] > res2[3] else res1^


def main():
    var v = Vogel()
    var n_rows = len(v.supply)
    var n_cols = len(v.demand)
    var results = List[List[Int]]()
    for _ in range(n_rows):
        results.append(List[Int](length=n_cols, fill=0))

    var supply_left = 0
    for s in v.supply:
        supply_left += s
    var total_cost = 0
    while supply_left > 0:
        var cell = v.next_cell()
        var r = cell[0]
        var c = cell[1]
        var q = min(v.demand[c], v.supply[r])
        v.demand[c] -= q
        if v.demand[c] == 0:
            v.col_done[c] = True
        v.supply[r] -= q
        if v.supply[r] == 0:
            v.row_done[r] = True
        results[r][c] = q
        supply_left -= q
        total_cost += q * v.costs[r][c]

    print("    A   B   C   D   E")
    var names = String("WXYZ")
    for i in range(n_rows):
        var line = String(names[byte=i : i + 1])
        for item in results[i]:
            line += "  "
            if item < 10:
                line += " "
            line += String(item)
        print(line)
    print("\nTotal Cost =", total_cost)
