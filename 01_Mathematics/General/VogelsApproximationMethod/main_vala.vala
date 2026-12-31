// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int[] supply;
int[] demand;
int[,] costs;
bool[] row_done;
bool[] col_done;

const int N_ROWS = 4;
const int N_COLS = 5;

// penalty, lowest cost and position of the lowest cost for row or column j
int[] diff(int j, int len, bool is_row) {
    int min1 = int.MAX;
    int min2 = int.MAX;
    int min_p = -1;
    for (int i = 0; i < len; i++) {
        if (is_row ? col_done[i] : row_done[i]) continue;
        int c = is_row ? costs[j, i] : costs[i, j];
        if (c < min1) {
            min2 = min1;
            min1 = c;
            min_p = i;
        } else if (c < min2) {
            min2 = c;
        }
    }
    return { min2 - min1, min1, min_p };
}

int[] max_penalty(int len1, int len2, bool is_row) {
    int md = int.MIN;
    int pc = -1;
    int pm = -1;
    int mc = -1;
    for (int i = 0; i < len1; i++) {
        if (is_row ? row_done[i] : col_done[i]) continue;
        int[] res = diff(i, len2, is_row);
        if (res[0] > md) {
            md = res[0];  // max diff
            pm = i;       // pos of max diff
            mc = res[1];  // min cost
            pc = res[2];  // pos of min cost
        }
    }
    if (is_row) return { pm, pc, mc, md };
    return { pc, pm, mc, md };
}

int[] next_cell() {
    int[] res1 = max_penalty(N_ROWS, N_COLS, true);
    int[] res2 = max_penalty(N_COLS, N_ROWS, false);
    if (res1[3] == res2[3]) return res1[2] < res2[2] ? res1 : res2;
    return res1[3] > res2[3] ? res2 : res1;
}

void main() {
    supply = { 50, 60, 50, 50 };
    demand = { 30, 20, 70, 30, 60 };
    costs = new int[4, 5];
    int[] data = { 16, 16, 13, 22, 17,
                   14, 14, 13, 19, 15,
                   19, 19, 20, 23, 50,
                   50, 12, 50, 15, 11 };
    for (int i = 0; i < N_ROWS; i++)
        for (int j = 0; j < N_COLS; j++)
            costs[i, j] = data[i * N_COLS + j];
    row_done = new bool[N_ROWS];
    col_done = new bool[N_COLS];
    int[,] results = new int[N_ROWS, N_COLS];

    int supply_left = 0;
    int total_cost = 0;
    for (int i = 0; i < N_ROWS; i++) supply_left += supply[i];
    while (supply_left > 0) {
        int[] cell = next_cell();
        int r = cell[0];
        int c = cell[1];
        int q = demand[c] <= supply[r] ? demand[c] : supply[r];
        demand[c] -= q;
        if (demand[c] == 0) col_done[c] = true;
        supply[r] -= q;
        if (supply[r] == 0) row_done[r] = true;
        results[r, c] = q;
        supply_left -= q;
        total_cost += q * costs[r, c];
    }

    print("    A   B   C   D   E\n");
    for (int i = 0; i < N_ROWS; i++) {
        var sb = new StringBuilder();
        sb.append_c((char) ('W' + i));
        for (int j = 0; j < N_COLS; j++) sb.append_printf("  %2d", results[i, j]);
        print("%s\n", sb.str);
    }
    print("\nTotal Cost = %d\n", total_cost);
}
