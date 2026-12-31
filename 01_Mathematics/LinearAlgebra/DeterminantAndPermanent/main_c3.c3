// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The permutations and their signs are stored flat (n! rows of n); whole-number results print with %.1f, as Python prints these floats.
import std::io;

struct Perms
{
    int n;
    int[8] p;  // permutation
    int[8] q;  // inverse permutation
    int[8] d;  // direction = 1 or -1
    int sign;
    int[1024] perms;
    int[128] signs;
    int count;
}

fn void permute(Perms* t, int k)
{
    int n = t.n;
    if (k >= n)
    {
        for (int i = 0; i < n; i++) t.perms[t.count * n + i] = t.p[i];
        t.signs[t.count] = t.sign;
        t.count++;
        t.sign *= -1;
        return;
    }
    permute(t, k + 1);
    for (int i = 0; i < k; i++)
    {
        int z = t.p[t.q[k] + t.d[k]];
        t.p[t.q[k]] = z;
        t.p[t.q[k] + t.d[k]] = k;
        t.q[z] = t.q[k];
        t.q[k] += t.d[k];
        permute(t, k + 1);
    }
    t.d[k] *= -1;
}

fn Perms johnson_trotter(int n)
{
    Perms t;
    t.n = n;
    t.sign = 1;
    t.count = 0;
    for (int i = 0; i < n; i++)
    {
        t.p[i] = i;
        t.q[i] = i;
        t.d[i] = -1;
    }
    permute(&t, 0);
    return t;
}

fn double determinant(double[] m, int n)
{
    Perms t = johnson_trotter(n);
    double sum = 0.0;
    for (int i = 0; i < t.count; i++)
    {
        double prod = 1.0;
        for (int j = 0; j < n; j++) prod *= m[j * n + t.perms[i * n + j]];
        sum += t.signs[i] * prod;
    }
    return sum;
}

fn double permanent(double[] m, int n)
{
    Perms t = johnson_trotter(n);
    double sum = 0.0;
    for (int i = 0; i < t.count; i++)
    {
        double prod = 1.0;
        for (int j = 0; j < n; j++) prod *= m[j * n + t.perms[i * n + j]];
        sum += prod;
    }
    return sum;
}

fn void show(double[] m, int n)
{
    io::printfn("m%d -> ", n);
    io::printfn("  determinant = %.1f", determinant(m, n));
    io::printfn("  permanent   = %.1f\n", permanent(m, n));
}

fn void main()
{
    show((double[]){ 1 }, 1);
    show((double[]){ 1, 2, 3, 4 }, 2);
    show((double[]){ 2, 9, 4, 7, 5, 3, 6, 1, 8 }, 3);
    show((double[]){ 1, 2, 3, 4, 4, 5, 6, 7, 7, 8, 9, 10, 10, 11, 12, 13 }, 4);
}
