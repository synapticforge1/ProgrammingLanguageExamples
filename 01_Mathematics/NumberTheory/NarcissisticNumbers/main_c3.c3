// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int MAX_LEN = 8;

struct Narcissistics
{
    long[10] power;
    long[MAX_LEN + 1] dsum;
    int[10] count;
    int len;
    long[1000] results;
    int nres;
}

fn void Narcissistics.check_perm(&self)
{
    int[10] out;
    long v = self.dsum[0];
    int ndigits = 0;
    if (v == 0)
    {
        out[0] = 1;
        ndigits = 1;
        if (out[0] > self.count[0]) return;
    }
    while (v > 0)
    {
        int c = (int)(v % 10);
        v /= 10;
        ndigits++;
        out[c] += 1;
        if (out[c] > self.count[c]) return;
    }
    if (ndigits == self.len)
    {
        self.results[self.nres] = self.dsum[0];
        self.nres++;
    }
}

fn void Narcissistics.narc2(&self, int pos, int start)
{
    if (pos == 0)
    {
        self.check_perm();
        return;
    }
    int d = start;
    while (true)
    {
        self.dsum[pos - 1] = self.dsum[pos] + self.power[d];
        self.count[d] += 1;
        self.narc2(pos - 1, d);
        self.count[d] -= 1;
        if (d == 0) break;
        d -= 1;
    }
}

fn void Narcissistics.show(&self, int n)
{
    self.len = n;
    self.nres = 0;
    for (int i = 0; i < 10; i++)
    {
        long p = 1;
        for (int j = 0; j < n; j++) p *= i;
        self.power[i] = p;
    }
    self.dsum[n] = 0;
    self.narc2(n, 9);
    // insertion sort of the results
    for (int i = 1; i < self.nres; i++)
    {
        long key = self.results[i];
        int j = i - 1;
        while (j >= 0 && self.results[j] > key)
        {
            self.results[j + 1] = self.results[j];
            j--;
        }
        self.results[j + 1] = key;
    }
    io::printf("length %d: ", n);
    for (int i = 0; i < self.nres; i++) io::printf("%d ", self.results[i]);
    io::printn("");
}

fn void main()
{
    Narcissistics narc;
    for (int i = 1; i <= MAX_LEN; i++) narc.show(i);
}
