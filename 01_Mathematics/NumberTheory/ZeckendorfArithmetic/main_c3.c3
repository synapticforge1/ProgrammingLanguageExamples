// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const String[3] DIG = { "00", "01", "10" };
const String[3] DIG1 = { "", "1", "10" };

struct Zeckendorf
{
    int d_val;
    int d_len;
}

fn Zeckendorf new_zeck(String x)
{
    Zeckendorf z;
    int q = 1;
    int i = (int)x.len - 1;
    z.d_len = i / 2;
    for (; i >= 0; i--)
    {
        z.d_val += (int)(x[i] - '0') * q;
        q *= 2;
    }
    return z;
}

fn void Zeckendorf.a(&self, int n)
{
    for (int i = n; ; i++)
    {
        if (self.d_len < i) { self.d_len = i; }
        switch ((self.d_val >> (i * 2)) & 3)
        {
            case 0:
            case 1:
                return;
            case 2:
                if (((self.d_val >> ((i + 1) * 2)) & 1) != 1) { return; }
                self.d_val += 1 << (i * 2 + 1);
                return;
            case 3:
                self.d_val &= ~(3 << (i * 2));
                self.b((i + 1) * 2);
        }
    }
}

fn void Zeckendorf.b(&self, int pos)
{
    if (pos == 0)
    {
        self.inc();
        return;
    }
    if (((self.d_val >> pos) & 1) == 0)
    {
        self.d_val += 1 << pos;
        self.a(pos / 2);
        if (pos > 1) { self.a(pos / 2 - 1); }
    }
    else
    {
        self.d_val &= ~(1 << pos);
        self.b(pos + 1);
        self.b(pos - (pos > 1 ? 2 : 1));
    }
}

fn void Zeckendorf.c(&self, int pos)
{
    if (((self.d_val >> pos) & 1) == 1)
    {
        self.d_val &= ~(1 << pos);
        return;
    }
    self.c(pos + 1);
    if (pos > 0)
    {
        self.b(pos - 1);
    }
    else
    {
        self.inc();
    }
}

fn void Zeckendorf.inc(&self)
{
    self.d_val++;
    self.a(0);
}

fn void Zeckendorf.plus_assign(&self, Zeckendorf z2)
{
    for (int gn = 0; gn < (z2.d_len + 1) * 2; gn++)
    {
        if (((z2.d_val >> gn) & 1) == 1) { self.b(gn); }
    }
}

fn void Zeckendorf.minus_assign(&self, Zeckendorf z2)
{
    for (int gn = 0; gn < (z2.d_len + 1) * 2; gn++)
    {
        if (((z2.d_val >> gn) & 1) == 1) { self.c(gn); }
    }
    while (self.d_len > 0 && ((self.d_val >> (self.d_len * 2)) & 3) == 0) { self.d_len--; }
}

fn void Zeckendorf.times_assign(&self, Zeckendorf z2)
{
    Zeckendorf na = z2;
    Zeckendorf nb = z2;
    Zeckendorf nr;
    for (int i = 0; i <= (self.d_len + 1) * 2; i++)
    {
        if (((self.d_val >> i) & 1) > 0) { nr.plus_assign(nb); }
        Zeckendorf nt = nb;
        nb.plus_assign(na);
        na = nt;
    }
    *self = nr;
}

fn void Zeckendorf.show(&self)
{
    if (self.d_val == 0)
    {
        io::printn("0");
        return;
    }
    io::print(DIG1[(self.d_val >> (self.d_len * 2)) & 3]);
    for (int i = self.d_len - 1; i >= 0; i--)
    {
        io::print(DIG[(self.d_val >> (i * 2)) & 3]);
    }
    io::printn("");
}

fn void main()
{
    io::printn("Addition:");
    Zeckendorf g = new_zeck("10");
    String[5] xs = { "10", "10", "1001", "1000", "10101" };
    foreach (x : xs)
    {
        g.plus_assign(new_zeck(x));
        g.show();
    }

    io::printn("\nSubtraction:");
    g = new_zeck("1000");
    g.minus_assign(new_zeck("101"));
    g.show();
    g = new_zeck("10101010");
    g.minus_assign(new_zeck("1010101"));
    g.show();

    io::printn("\nMultiplication:");
    g = new_zeck("1001");
    g.times_assign(new_zeck("101"));
    g.show();
    g = new_zeck("101010");
    g.plus_assign(new_zeck("101"));
    g.show();
}
