// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
module pi;
import std::io, std::time::clock;

const ulong BILLION = 1_000_000_000;

alias PiDigits = fn void(int n, char[] digits);

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
fn void one_digit_at_a_time(int n, char[] digits)
{
    int passes = n + 10;
    int places = passes * 10 / 3 + 10;
    int[] rest = mem::new_array(int, places);
    defer mem::free(rest);
    rest[..] = 2;
    for (int done = 0; done < passes; done++)
    {
        int carry = 0;
        for (int i = places - 1; i > 0; i--)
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
        digits[done] = (char)('0' + digit);
    }
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
fn void nine_digits_at_a_time(int n, char[] digits)
{
    int passes = (n + 7) / 9 + 1;
    uint[] rest = mem::new_array(uint, (sz)passes * 30 + 10);
    defer mem::free(rest);
    rest[..] = 2;
    ulong[] groups = mem::new_array(ulong, passes);
    defer mem::free(groups);
    for (int done = 0; done < passes; done++)
    {
        ulong carry = 0;
        for (ulong i = (ulong)(passes - done) * 30 + 9; i > 0; i--)
        {
            ulong number = (ulong)rest[i] * BILLION + carry;
            ulong whole = number / (2 * i + 1);
            rest[i] = (uint)(number - whole * (2 * i + 1));
            carry = whole * i;
        }
        if (done == 0)
        {
            carry += 2 * BILLION; // the first group is 3141592653
        }
        else if (carry >= BILLION)
        {
            carry -= BILLION;
            int last = done - 1;
            while (groups[last] == BILLION - 1) groups[last--] = 0;
            groups[last]++;
        }
        groups[done] = carry;
    }
    // The first group has ten digits and the others nine.
    int end = 10;
    foreach (g, group : groups)
    {
        for (int i = end - 1; i >= (g > 0 ? end - 9 : 0); i--)
        {
            digits[i] = (char)('0' + group % 10);
            group /= 10;
        }
        end += 9;
    }
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
struct Mpz
{
    CInt allocated;
    CInt size;
    void* limbs;
}

extern fn void mpz_init(Mpz* x) @cname("__gmpz_init");
extern fn void mpz_clear(Mpz* x) @cname("__gmpz_clear");
extern fn void mpz_import(Mpz* x, usz count, CInt order, usz size, CInt endian, usz nails, ulong* from) @cname("__gmpz_import");
extern fn void mpz_mul(Mpz* x, Mpz* a, Mpz* b) @cname("__gmpz_mul");
extern fn void mpz_addmul(Mpz* x, Mpz* a, Mpz* b) @cname("__gmpz_addmul");
extern fn void mpz_submul(Mpz* x, Mpz* a, Mpz* b) @cname("__gmpz_submul");
extern fn void mpz_ui_pow_ui(Mpz* x, CULong base, CULong exponent) @cname("__gmpz_ui_pow_ui");
extern fn void mpz_sqrt(Mpz* x, Mpz* a) @cname("__gmpz_sqrt");
extern fn void mpz_tdiv_q(Mpz* x, Mpz* a, Mpz* b) @cname("__gmpz_tdiv_q");
extern fn char* mpz_get_str(char* text, CInt base, Mpz* x) @cname("__gmpz_get_str");

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
fn void Mpz.set(&self, ulong value) => mpz_import(self, 1, -1, 8, 0, 0, &value);

fn void Mpz.init(&self, ulong value)
{
    mpz_init(self);
    self.set(value);
}

struct Sum
{
    Mpz p;
    Mpz q;
    Mpz t;
}

fn void Sum.init(&self)
{
    self.p.init(1);
    self.q.init(1);
    self.t.init(0);
}

fn void Sum.free(&self)
{
    mpz_clear(&self.p);
    mpz_clear(&self.q);
    mpz_clear(&self.t);
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
fn void add_terms(ulong a, ulong b, Sum* s)
{
    if (b - a <= 32)
    {
        Mpz factor;
        factor.init(0);
        defer mpz_clear(&factor);
        for (ulong k = a; k < b; k++)
        {
            if (k > 0)
            {
                factor.set((6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                mpz_mul(&s.p, &s.p, &factor);
                ulong[2] factors = { k * k * k, 10939058860032000 };
                foreach (value : factors)
                {
                    factor.set(value);
                    mpz_mul(&s.q, &s.q, &factor);
                    mpz_mul(&s.t, &s.t, &factor);
                }
            }
            factor.set(545140134 * k + 13591409);
            if (k % 2 == 1)
            {
                mpz_submul(&s.t, &s.p, &factor);
            }
            else
            {
                mpz_addmul(&s.t, &s.p, &factor);
            }
        }
        return;
    }
    ulong middle = (a + b) / 2;
    Sum right;
    right.init();
    defer right.free();
    add_terms(a, middle, s);
    add_terms(middle, b, &right);
    mpz_mul(&s.t, &s.t, &right.q);
    mpz_addmul(&s.t, &s.p, &right.t);
    mpz_mul(&s.p, &s.p, &right.p);
    mpz_mul(&s.q, &s.q, &right.q);
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
fn void all_at_once(int n, char[] digits)
{
    Sum s;
    s.init();
    defer s.free();
    Mpz root;
    root.init(0);
    defer mpz_clear(&root);
    Mpz factor;
    factor.init(10005);
    defer mpz_clear(&factor);
    add_terms(0, (ulong)n / 14 + 2, &s);
    mpz_ui_pow_ui(&root, 10, (CULong)(2 * n + 10));
    mpz_mul(&root, &root, &factor);
    mpz_sqrt(&root, &root); // has 6 digits more than needed
    mpz_mul(&s.q, &s.q, &root);
    factor.set(426880);
    mpz_mul(&s.q, &s.q, &factor);
    factor.set(1_000_000);
    mpz_mul(&s.t, &s.t, &factor);
    mpz_tdiv_q(&s.q, &s.q, &s.t);
    mpz_get_str(digits.ptr, 10, &s.q);
}

fn void report(String name, int n, PiDigits pi_digits)
{
    char[] digits = mem::new_array(char, (sz)n + 20); // room for the spare digits
    defer mem::free(digits);
    Clock start = clock::now();
    pi_digits(n, digits);
    double ms = (double)start.mark() / 1e6;
    int sum;
    foreach (digit : digits[:n]) sum += digit - '0';
    io::printfn("%s, %d digits: ends in %s, sum of the digits = %d", name, n, (String)digits[n - 10:10], sum);
    io::eprintfn("%s, %d digits: %.3f ms", name, n, ms);
}

fn void main()
{
    report("One digit at a time", 1000, &one_digit_at_a_time);
    report("Nine digits at a time", 1000, &nine_digits_at_a_time);
    report("All at once", 1000, &all_at_once);
    report("All at once", 10000, &all_at_once);
}
