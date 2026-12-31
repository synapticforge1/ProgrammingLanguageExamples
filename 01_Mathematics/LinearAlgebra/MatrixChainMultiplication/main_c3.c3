// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn String[] one(String x)
{
    String[] r = mem::new_array(String, 1);
    r[0] = x;
    return r;
}

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
fn String[] aux(int n, int k)
{
    String[] r;
    if (n == 1)
    {
        r = one(string::format(mem, "%d", k));
    }
    else if (n == 2)
    {
        r = one(string::format(mem, "[%d, %d]", k, k + 1));
    }
    else
    {
        for (int i = 1; i < n; i++)
        {
            foreach (u : aux(i, k))
            {
                foreach (v : aux(n - i, k + i))
                {
                    String t = string::format(mem, "[%s, %s]", u, v);
                    String[] nr = mem::new_array(String, r.len + 1);
                    foreach (idx, x : r) nr[idx] = x;
                    nr[r.len] = t;
                    r = nr;
                }
            }
        }
    }
    return r;
}

fn void order(int[][] s, int i, int j)
{
    if (i == j)
    {
        io::printf("%c", (char)(i + 65));
    }
    else
    {
        io::printf("(");
        order(s, i, s[i][j]);
        order(s, s[i][j] + 1, j);
        io::printf(")");
    }
}

fn void run(int[] dims)
{
    int n = (int)dims.len - 1;
    int[][] m = mem::new_array(int[], n);
    int[][] s = mem::new_array(int[], n);
    for (int i = 0; i < n; i++)
    {
        m[i] = mem::new_array(int, n);
        s[i] = mem::new_array(int, n);
    }
    for (int len = 1; len < n; len++)
    {
        for (int i = 0; i < n - len; i++)
        {
            int j = i + len;
            m[i][j] = 2147483647;
            for (int k = i; k < j; k++)
            {
                int cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1];
                if (cost < m[i][j])
                {
                    m[i][j] = cost;
                    s[i][j] = k;
                }
            }
        }
    }
    io::printf("Dims  : [");
    foreach (idx, d : dims)
    {
        if (idx > 0) io::printf(", ");
        io::printf("%d", d);
    }
    io::printn("]");
    io::printf("Order : ");
    order(s, 0, n - 1);
    io::printf("\nCost  : %d\n\n", m[0][n - 1]);
}

fn void main()
{
    foreach (u : aux(4, 0)) io::printn(u);
    io::printn("");
    run({ 5, 6, 3, 1 });
    run({ 1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2 });
    run({ 1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10 });
}
