// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int N_ROWS = 4;
const int N_COLS = 5;
const int INT_MAX = 2147483647;

int[4] supply = { 50, 60, 50, 50 };
int[5] demand = { 30, 20, 70, 30, 60 };

int[5][4] costs = {
    { 16, 16, 13, 22, 17 },
    { 14, 14, 13, 19, 15 },
    { 19, 19, 20, 23, 50 },
    { 50, 12, 50, 15, 11 }
};

bool[4] row_done;
bool[5] col_done;

// penalty, lowest cost and position of the lowest cost for row or column j
fn void diff(int j, int len, bool is_row, int[3]* res)
{
    int min1 = INT_MAX;
    int min2 = min1;
    int min_p = -1;
    for (int i = 0; i < len; i++)
    {
        if (is_row ? col_done[i] : row_done[i]) continue;
        int c = is_row ? costs[j][i] : costs[i][j];
        if (c < min1)
        {
            min2 = min1;
            min1 = c;
            min_p = i;
        }
        else if (c < min2)
        {
            min2 = c;
        }
    }
    (*res)[0] = min2 - min1;
    (*res)[1] = min1;
    (*res)[2] = min_p;
}

fn void max_penalty(int len1, int len2, bool is_row, int[4]* res)
{
    int pc = -1;
    int pm = -1;
    int mc = -1;
    int md = -INT_MAX - 1;
    int[3] res2;

    for (int i = 0; i < len1; i++)
    {
        if (is_row ? row_done[i] : col_done[i]) continue;
        diff(i, len2, is_row, &res2);
        if (res2[0] > md)
        {
            md = res2[0];  // max diff
            pm = i;        // pos of max diff
            mc = res2[1];  // min cost
            pc = res2[2];  // pos of min cost
        }
    }

    if (is_row)
    {
        (*res)[0] = pm;
        (*res)[1] = pc;
    }
    else
    {
        (*res)[0] = pc;
        (*res)[1] = pm;
    }
    (*res)[2] = mc;
    (*res)[3] = md;
}

fn void next_cell(int[4]* res)
{
    int[4] res1;
    int[4] res2;
    max_penalty(N_ROWS, N_COLS, true, &res1);
    max_penalty(N_COLS, N_ROWS, false, &res2);

    if (res1[3] == res2[3])
    {
        if (res1[2] < res2[2])
        {
            *res = res1;
        }
        else
        {
            *res = res2;
        }
        return;
    }
    if (res1[3] > res2[3])
    {
        *res = res2;
    }
    else
    {
        *res = res1;
    }
}

fn void main()
{
    int supply_left = 0;
    int total_cost = 0;
    int[4] cell;
    int[5][4] results;

    for (int i = 0; i < N_ROWS; i++) supply_left += supply[i];
    while (supply_left > 0)
    {
        next_cell(&cell);
        int r = cell[0];
        int c = cell[1];
        int q = (demand[c] <= supply[r]) ? demand[c] : supply[r];
        demand[c] -= q;
        if (demand[c] == 0) col_done[c] = true;
        supply[r] -= q;
        if (supply[r] == 0) row_done[r] = true;
        results[r][c] = q;
        supply_left -= q;
        total_cost += q * costs[r][c];
    }

    io::printn("    A   B   C   D   E");
    for (int i = 0; i < N_ROWS; i++)
    {
        io::printf("%c", (char)('W' + i));
        for (int j = 0; j < N_COLS; j++) io::printf("  %2d", results[i][j]);
        io::printn("");
    }
    io::printfn("\nTotal Cost = %d", total_cost);
}
