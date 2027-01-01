// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
import core.stdc.config : c_ulong;
import core.time : MonoTime;
import std.array : appender;
import std.format : formattedWrite;
import std.stdio : stderr, writefln;

enum BILLION = 1_000_000_000;

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
char[] oneDigitAtATime(int n)
{
    int passes = n + 10, places = passes * 10 / 3 + 10;
    auto rest = new int[places];
    rest[] = 2;
    auto digits = new char[passes];
    foreach (done; 0 .. passes)
    {
        int carry = 0;
        foreach_reverse (i; 1 .. places)
        {
            int number = rest[i] * 10 + carry;
            rest[i] = number % (2 * i + 1);
            carry = number / (2 * i + 1) * i;
        }
        int number = rest[0] * 10 + carry;
        int digit = number / 10;
        rest[0] = number % 10;
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if (digit == 10)
        {
            digit = 0;
            int last = done - 1;
            while (digits[last] == '9') digits[last--] = '0';
            digits[last]++;
        }
        digits[done] = cast(char)('0' + digit);
    }
    return digits[0 .. n];
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
char[] nineDigitsAtATime(int n)
{
    int passes = (n + 7) / 9 + 1;
    auto rest = new uint[passes * 30 + 10];
    rest[] = 2;
    auto groups = new ulong[passes];
    foreach (done; 0 .. passes)
    {
        ulong carry = 0;
        foreach_reverse (ulong i; 1 .. (passes - done) * 30 + 10)
        {
            ulong number = cast(ulong) rest[i] * BILLION + carry;
            ulong whole = number / (2 * i + 1);
            rest[i] = cast(uint)(number - whole * (2 * i + 1));
            carry = whole * i;
        }
        if (done == 0) carry += 2L * BILLION; // the first group is 3141592653
        else if (carry >= BILLION)
        {
            carry -= BILLION;
            int last = done - 1;
            while (groups[last] == BILLION - 1) groups[last--] = 0;
            groups[last]++;
        }
        groups[done] = carry;
    }
    auto digits = appender!(char[]);
    foreach (group; groups) digits.formattedWrite!"%09d"(group);
    return digits[][0 .. n];
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
struct Mpz
{
    int allocated, size;
    void* limbs;
}

extern (C) @nogc nothrow
{
    pragma(mangle, "__gmpz_init") void mpz_init(ref Mpz x);
    pragma(mangle, "__gmpz_clear") void mpz_clear(ref Mpz x);
    pragma(mangle, "__gmpz_import") void mpz_import(ref Mpz x, size_t count, int order, size_t size, int endian, size_t nails,
        const ulong* from);
    pragma(mangle, "__gmpz_mul") void mpz_mul(ref Mpz x, ref const Mpz a, ref const Mpz b);
    pragma(mangle, "__gmpz_addmul") void mpz_addmul(ref Mpz x, ref const Mpz a, ref const Mpz b);
    pragma(mangle, "__gmpz_submul") void mpz_submul(ref Mpz x, ref const Mpz a, ref const Mpz b);
    pragma(mangle, "__gmpz_ui_pow_ui") void mpz_ui_pow_ui(ref Mpz x, c_ulong base, c_ulong exponent);
    pragma(mangle, "__gmpz_sqrt") void mpz_sqrt(ref Mpz x, ref const Mpz a);
    pragma(mangle, "__gmpz_tdiv_q") void mpz_tdiv_q(ref Mpz x, ref const Mpz a, ref const Mpz b);
    pragma(mangle, "__gmpz_get_str") char* mpz_get_str(char* text, int base, ref const Mpz x);
}

// An mpz_t that frees its memory at the end of its life. The operators change the number in place, so no new one is made.
struct Big
{
    Mpz number;
    @disable this();
    @disable this(this);
    this(ulong value)
    {
        mpz_init(number);
        this = value;
    }
    ~this() { mpz_clear(number); }
    // mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
    void opAssign(ulong value) { mpz_import(number, 1, -1, value.sizeof, 0, 0, &value); }
    void opOpAssign(string op : "*")(ref const Big by) { mpz_mul(number, number, by.number); }
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
void addTerms(int a, int b, ref Big p, ref Big q, ref Big t)
{
    if (b - a <= 32)
    {
        auto factor = Big(0);
        p = 1;
        q = 1;
        t = 0;
        foreach (ulong k; a .. b)
        {
            if (k > 0)
            {
                factor = (6 * k - 5) * (2 * k - 1) * (6 * k - 1);
                p *= factor;
                foreach (value; [k * k * k, 10939058860032000])
                {
                    factor = value;
                    q *= factor;
                    t *= factor;
                }
            }
            factor = 545140134 * k + 13591409;
            if (k % 2) mpz_submul(t.number, p.number, factor.number);
            else mpz_addmul(t.number, p.number, factor.number);
        }
        return;
    }
    int middle = (a + b) / 2;
    auto p2 = Big(0), q2 = Big(0), t2 = Big(0);
    addTerms(a, middle, p, q, t);
    addTerms(middle, b, p2, q2, t2);
    t *= q2;
    mpz_addmul(t.number, p.number, t2.number);
    p *= p2;
    q *= q2;
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
char[] allAtOnce(int n)
{
    auto p = Big(0), q = Big(0), t = Big(0), root = Big(0), factor = Big(10005);
    addTerms(0, n / 14 + 2, p, q, t);
    mpz_ui_pow_ui(root.number, 10, 2 * n + 10);
    root *= factor;
    mpz_sqrt(root.number, root.number); // has 6 digits more than needed
    q *= root;
    factor = 426880;
    q *= factor;
    factor = 1_000_000;
    t *= factor;
    mpz_tdiv_q(q.number, q.number, t.number);
    auto digits = new char[n + 2];
    mpz_get_str(digits.ptr, 10, q.number);
    return digits[0 .. n];
}

void report(string name, int n, char[] function(int) piDigits)
{
    auto start = MonoTime.currTime;
    char[] digits = piDigits(n);
    double ms = (MonoTime.currTime - start).total!"nsecs" / 1e6;
    int total = 0;
    foreach (digit; digits) total += digit - '0';
    writefln("%s, %d digits: ends in %s, sum of the digits = %d", name, n, digits[$ - 10 .. $], total);
    stderr.writefln("%s, %d digits: %.3f ms", name, n, ms);
}

void main()
{
    report("One digit at a time", 1000, &oneDigitAtATime);
    report("Nine digits at a time", 1000, &nineDigitsAtATime);
    report("All at once", 1000, &allAtOnce);
    report("All at once", 10000, &allAtOnce);
}
