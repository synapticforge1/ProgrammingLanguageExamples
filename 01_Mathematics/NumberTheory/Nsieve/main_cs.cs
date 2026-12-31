// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
static void Nsieve(int n)
{
    int count = 0;
    var flags = new bool[n];
    for (int i = 2; i < n; i++)
    {
        if (!flags[i])
        {
            count++;
            for (int j = i << 1; j < n; j += i) flags[j] = true;
        }
    }
    System.Console.WriteLine($"Primes up to {n,8} {count,8}");
}

int n = args.Length > 0 ? int.Parse(args[0]) : 4;
for (int i = 0; i < 3; i++) Nsieve(10000 << (n - i));
