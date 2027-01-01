// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
// Note: `valac` builds without optimization unless told to; build a speed test with `-X -O2`.

const uint64 BILLION = 1000000000;

delegate string PiDigits (int n);

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
string one_digit_at_a_time (int n) {
    int passes = n + 10, places = passes * 10 / 3 + 10;
    var rest = new int[places];
    for (int i = 0; i < places; i++) rest[i] = 2;
    var digits = new uint8[passes + 1];
    for (int done = 0; done < passes; done++) {
        int carry = 0;
        for (int i = places - 1; i > 0; i--) {
            int number = rest[i] * 10 + carry;
            rest[i] = number % (2 * i + 1);
            carry = number / (2 * i + 1) * i;
        }
        int first = rest[0] * 10 + carry;
        int digit = first / 10;
        rest[0] = first % 10;
        // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if (digit == 10) {
            digit = 0;
            int last = done - 1;
            while (digits[last] == '9') digits[last--] = '0';
            digits[last]++;
        }
        digits[done] = (uint8) ('0' + digit);
    }
    return ((string) digits).substring (0, n);
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
string nine_digits_at_a_time (int n) {
    int passes = (n + 7) / 9 + 1, places = passes * 30 + 10;
    var rest = new uint32[places];
    for (int i = 0; i < places; i++) rest[i] = 2;
    var groups = new uint64[passes];
    for (int done = 0; done < passes; done++) {
        uint64 carry = 0;
        for (uint64 i = (passes - done) * 30 + 9; i > 0; i--) {
            uint64 number = rest[i] * BILLION + carry;
            uint64 whole = number / (2 * i + 1);
            rest[i] = (uint32) (number - whole * (2 * i + 1));
            carry = whole * i;
        }
        if (done == 0) {
            carry += 2 * BILLION; // the first group is 3141592653
        } else if (carry >= BILLION) {
            carry -= BILLION;
            int last = done - 1;
            while (groups[last] == BILLION - 1) groups[last--] = 0;
            groups[last]++;
        }
        groups[done] = carry;
    }
    var digits = new StringBuilder ();
    foreach (uint64 group in groups) digits.append_printf ("%09" + uint64.FORMAT_MODIFIER + "u", group);
    return digits.str.substring (0, n);
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
// Note: Vala passes a struct as a copy, and GMP then does not see that it changes one of the numbers it reads. So these are all `ref`.
[CCode (cname = "__mpz_struct", cheader_filename = "gmp.h", cprefix = "mpz_", destroy_function = "mpz_clear", has_type_id = false)]
extern struct Mpz {
    [CCode (cname = "mpz_init")]
    public Mpz ();
    // this = a number of `count` words
    [CCode (cheader_filename = "gmp.h")]
    public extern void import (size_t count, int order, size_t size, int endian, size_t nails, uint64* from);
    [CCode (cheader_filename = "gmp.h")]
    public extern void mul (ref Mpz a, ref Mpz b); // this = a * b
    [CCode (cheader_filename = "gmp.h")]
    public extern void addmul (ref Mpz a, ref Mpz b); // this += a * b
    [CCode (cheader_filename = "gmp.h")]
    public extern void submul (ref Mpz a, ref Mpz b); // this -= a * b
    [CCode (cheader_filename = "gmp.h")]
    public extern void ui_pow_ui (ulong base, ulong exponent);
    [CCode (cheader_filename = "gmp.h")]
    public extern void sqrt (ref Mpz a);
    [CCode (cheader_filename = "gmp.h")]
    public extern void tdiv_q (ref Mpz a, ref Mpz b); // this = a / b
}
[CCode (cname = "mpz_get_str", cheader_filename = "gmp.h")]
extern unowned string mpz_get_str (char* text, int base, Mpz x);

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
void set (ref Mpz number, uint64 value) {
    number.import (1, -1, sizeof (uint64), 0, 0, &value);
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
void add_terms (int a, int b, ref Mpz p, ref Mpz q, ref Mpz t) {
    if (b - a <= 32) {
        var factor = Mpz ();
        set (ref p, 1);
        set (ref q, 1);
        set (ref t, 0);
        for (uint64 k = a; k < b; k++) {
            if (k > 0) {
                set (ref factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1));
                p.mul (ref p, ref factor);
                set (ref factor, k * k * k);
                q.mul (ref q, ref factor);
                t.mul (ref t, ref factor);
                set (ref factor, 10939058860032000);
                q.mul (ref q, ref factor);
                t.mul (ref t, ref factor);
            }
            set (ref factor, 545140134 * k + 13591409);
            if (k % 2 == 1) t.submul (ref p, ref factor);
            else t.addmul (ref p, ref factor);
        }
        return;
    }
    int middle = (a + b) / 2;
    var p2 = Mpz (), q2 = Mpz (), t2 = Mpz ();
    add_terms (a, middle, ref p, ref q, ref t);
    add_terms (middle, b, ref p2, ref q2, ref t2);
    t.mul (ref t, ref q2);
    t.addmul (ref p, ref t2);
    p.mul (ref p, ref p2);
    q.mul (ref q, ref q2);
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
string all_at_once (int n) {
    var p = Mpz (), q = Mpz (), t = Mpz (), root = Mpz (), factor = Mpz ();
    add_terms (0, n / 14 + 2, ref p, ref q, ref t);
    root.ui_pow_ui (10, 2 * n + 10);
    set (ref factor, 10005);
    root.mul (ref root, ref factor);
    root.sqrt (ref root); // has 6 digits more than needed
    q.mul (ref q, ref root);
    set (ref factor, 426880);
    q.mul (ref q, ref factor);
    set (ref factor, 1000000);
    t.mul (ref t, ref factor);
    q.tdiv_q (ref q, ref t);
    var digits = new uint8[n + 2];
    mpz_get_str ((char*) digits, 10, q);
    return ((string) digits).substring (0, n);
}

void report (string name, int n, PiDigits pi_digits) {
    var timer = new Timer ();
    string digits = pi_digits (n);
    timer.stop ();
    int sum = 0;
    for (int i = 0; i < n; i++) sum += digits[i] - '0';
    print ("%s, %d digits: ends in %s, sum of the digits = %d\n", name, n, digits.substring (n - 10), sum);
    stderr.printf ("%s, %d digits: %.3f ms\n", name, n, timer.elapsed () * 1000);
}

void main () {
    report ("One digit at a time", 1000, one_digit_at_a_time);
    report ("Nine digits at a time", 1000, nine_digits_at_a_time);
    report ("All at once", 1000, all_at_once);
    report ("All at once", 10000, all_at_once);
}
