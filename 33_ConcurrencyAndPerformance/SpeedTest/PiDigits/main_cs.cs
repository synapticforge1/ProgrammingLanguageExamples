// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
// Note (.NET 10): a single C# file is built as a debug program, so a speed test has to ask for optimized code.
#:property Optimize=true
#:property AllowUnsafeBlocks=true
using System.Diagnostics;
using System.Globalization;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Text;

// verify says where the library is; without it the system looks for "gmp" itself.
NativeLibrary.SetDllImportResolver(Assembly.GetExecutingAssembly(), (name, _, _) =>
    NativeLibrary.TryLoad(Environment.GetEnvironmentVariable("EXAMPLE_LIBRARY") ?? name, out nint library) ? library : 0);

Report("One digit at a time", 1000, Pi.OneDigitAtATime);
Report("Nine digits at a time", 1000, Pi.NineDigitsAtATime);
Report("All at once", 1000, Pi.AllAtOnce);
Report("All at once", 10000, Pi.AllAtOnce);

static void Report(string name, int n, Func<int, string> piDigits)
{
    var clock = Stopwatch.StartNew();
    string digits = piDigits(n);
    double ms = clock.Elapsed.TotalMilliseconds;
    Console.WriteLine($"{name}, {n} digits: ends in {digits[^10..]}, sum of the digits = {digits.Sum(digit => digit - '0')}");
    Console.Error.WriteLine(string.Create(CultureInfo.InvariantCulture, $"{name}, {n} digits: {ms:F3} ms"));
}

static class Pi
{
    const ulong Billion = 1_000_000_000;

    // The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits
    // are all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one
    // digit of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static string OneDigitAtATime(int n)
    {
        int passes = n + 10;
        var rest = new uint[passes * 10 / 3 + 10];
        Array.Fill(rest, 2u);
        var digits = new char[passes];
        for (int done = 0; done < passes; done++)
        {
            uint carry = 0;
            for (int i = rest.Length - 1; i > 0; i--)
            {
                uint odd = (uint)(2 * i + 1), number = rest[i] * 10 + carry;
                uint whole = number / odd;
                rest[i] = number - whole * odd;
                carry = whole * (uint)i;
            }
            uint first = rest[0] * 10 + carry;
            uint digit = first / 10;
            rest[0] = first % 10;
            // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
            if (digit == 10)
            {
                digit = 0;
                int last = done - 1;
                while (digits[last] == '9') digits[last--] = '0';
                digits[last]++;
            }
            digits[done] = (char)('0' + digit);
        }
        return new string(digits, 0, n);
    }

    // The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass
    // can leave out the last 30 places of the one before. The last group is a spare one.
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    public static string NineDigitsAtATime(int n)
    {
        int passes = (n + 7) / 9 + 1;
        var rest = new uint[passes * 30 + 10];
        Array.Fill(rest, 2u);
        var groups = new ulong[passes];
        for (int done = 0; done < passes; done++)
        {
            ulong carry = 0;
            for (int i = (passes - done) * 30 + 9; i > 0; i--)
            {
                ulong odd = (ulong)(2 * i + 1), number = rest[i] * Billion + carry;
                ulong whole = number / odd;
                rest[i] = (uint)(number - whole * odd);
                carry = whole * (ulong)i;
            }
            if (done == 0)
            {
                carry += 2 * Billion; // the first group is 3141592653
            }
            else if (carry >= Billion)
            {
                carry -= Billion;
                int last = done - 1;
                while (groups[last] == Billion - 1) groups[last--] = 0;
                groups[last]++;
            }
            groups[done] = carry;
        }
        var digits = new StringBuilder();
        foreach (ulong group in groups) digits.Append(group.ToString("D9", CultureInfo.InvariantCulture));
        return digits.ToString(0, n);
    }

    // Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after
    // them have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large
    // numbers.
    static (Mpz P, Mpz Q, Mpz T) AddTerms(ulong a, ulong b)
    {
        if (b - a <= 32)
        {
            Mpz p = new(1), q = new(1), t = new(0);
            using Mpz factor = new(0);
            for (ulong k = a; k < b; k++)
            {
                if (k > 0)
                {
                    factor.Set((6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                    p.Multiply(factor);
                    factor.Set(k * k * k);
                    q.Multiply(factor);
                    t.Multiply(factor);
                    factor.Set(10939058860032000);
                    q.Multiply(factor);
                    t.Multiply(factor);
                }
                factor.Set(545140134 * k + 13591409);
                if (k % 2 == 1) t.SubtractProduct(p, factor);
                else t.AddProduct(p, factor);
            }
            return (p, q, t);
        }
        ulong middle = (a + b) / 2;
        var left = AddTerms(a, middle);
        var (p2, q2, t2) = AddTerms(middle, b);
        using (p2) using (q2) using (t2)
        {
            left.T.Multiply(q2);
            left.T.AddProduct(left.P, t2);
            left.P.Multiply(p2);
            left.Q.Multiply(q2);
        }
        return left;
    }

    // Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
    public static string AllAtOnce(int n)
    {
        var (p, q, t) = AddTerms(0, (ulong)n / 14 + 2);
        using (p) using (q) using (t)
        {
            using Mpz root = new(0), factor = new(10005);
            root.SetPower(10, 2 * n + 10);
            root.Multiply(factor);
            root.SetSquareRoot(); // has 6 digits more than needed
            q.Multiply(root);
            factor.Set(426880);
            q.Multiply(factor);
            factor.Set(1_000_000);
            t.Multiply(factor);
            q.Divide(t);
            return q.ToDigits(n);
        }
    }
}

// A number of GMP, a library for large whole numbers. Every method changes the number in place, so no new one is made.
sealed unsafe class Mpz : IDisposable
{
    struct Parts
    {
        public int Allocated, Size;
        public void* Limbs;
    }

    readonly Parts* x = (Parts*)NativeMemory.Alloc((nuint)sizeof(Parts));

    public Mpz(ulong value)
    {
        Init(x);
        Set(value);
    }
    public void Dispose()
    {
        Clear(x);
        NativeMemory.Free(x);
    }
    // mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
    public void Set(ulong value) => Import(x, 1, -1, 8, 0, 0, &value);
    public void Multiply(Mpz by) => Mul(x, x, by.x);
    public void AddProduct(Mpz a, Mpz b) => AddMul(x, a.x, b.x);
    public void SubtractProduct(Mpz a, Mpz b) => SubMul(x, a.x, b.x);
    public void SetPower(uint number, int exponent) => Power(x, new CULong(number), new CULong((uint)exponent));
    public void SetSquareRoot() => Sqrt(x, x);
    public void Divide(Mpz by) => Quotient(x, x, by.x);
    public string ToDigits(int n)
    {
        var text = new byte[n + 2];
        fixed (byte* start = text) GetString(start, 10, x);
        return Encoding.ASCII.GetString(text, 0, n);
    }

    [DllImport("gmp", EntryPoint = "__gmpz_init")] static extern void Init(Parts* x);
    [DllImport("gmp", EntryPoint = "__gmpz_clear")] static extern void Clear(Parts* x);
    [DllImport("gmp", EntryPoint = "__gmpz_import")]
    static extern void Import(Parts* x, nuint count, int order, nuint size, int endian, nuint nails, ulong* from);
    [DllImport("gmp", EntryPoint = "__gmpz_mul")] static extern void Mul(Parts* x, Parts* a, Parts* b);
    [DllImport("gmp", EntryPoint = "__gmpz_addmul")] static extern void AddMul(Parts* x, Parts* a, Parts* b);
    [DllImport("gmp", EntryPoint = "__gmpz_submul")] static extern void SubMul(Parts* x, Parts* a, Parts* b);
    [DllImport("gmp", EntryPoint = "__gmpz_ui_pow_ui")] static extern void Power(Parts* x, CULong number, CULong exponent);
    [DllImport("gmp", EntryPoint = "__gmpz_sqrt")] static extern void Sqrt(Parts* x, Parts* a);
    [DllImport("gmp", EntryPoint = "__gmpz_tdiv_q")] static extern void Quotient(Parts* x, Parts* a, Parts* b);
    [DllImport("gmp", EntryPoint = "__gmpz_get_str")] static extern byte* GetString(byte* text, int numberBase, Parts* x);
}
