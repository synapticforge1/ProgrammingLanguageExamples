// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

const int WIDTH = 8;

int[3] sizes;
int nb;
int[24] blocks;

fn void show_partition()
{
    io::print("    [");
    for (int i = 0; i < nb; i++)
    {
        if (i > 0) { io::print(", "); }
        io::print("[");
        for (int j = 0; j < sizes[i]; j++)
        {
            if (j > 0) { io::print(", "); }
            io::printf("%d", blocks[i * WIDTH + j]);
        }
        io::print("]");
    }
    io::printn("]");
}

// choose sizes[b] of the unused numbers (taking the first one before skipping it), then go on with the next block
fn void pick(int[8] rest, int n, int b, int i, int k, uint mask)
{
    if (k == 0)
    {
        int[8] next;
        int nn = 0;
        int c = 0;
        for (int t = 0; t < n; t++)
        {
            if ((mask & ((uint)1 << t)) != 0)
            {
                blocks[b * WIDTH + c] = rest[t];
                c++;
            }
            else
            {
                next[nn] = rest[t];
                nn++;
            }
        }
        go(next, nn, b + 1);
        return;
    }
    if (n - i < k) { return; }
    pick(rest, n, b, i + 1, k - 1, mask | ((uint)1 << i));
    pick(rest, n, b, i + 1, k, mask);
}

fn void go(int[8] rest, int n, int b)
{
    if (b == nb)
    {
        show_partition();
        return;
    }
    pick(rest, n, b, 0, sizes[b], 0);
}

fn void partitions(int[] szs)
{
    io::print("\npartitions([");
    int total = 0;
    nb = (int)szs.len;
    for (int i = 0; i < nb; i++)
    {
        sizes[i] = szs[i];
        total += szs[i];
        if (i > 0) { io::print(", "); }
        io::printf("%d", szs[i]);
    }
    io::print("]) -> \n\n");
    int[8] all;
    for (int i = 0; i < total; i++) { all[i] = i + 1; }
    go(all, total, 0);
}

fn void main()
{
    io::printn("Tests of the partitions function:");
    partitions({ 2, 0, 2 });
    partitions({ 1, 1, 1 });
}
