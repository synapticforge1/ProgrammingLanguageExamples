// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
module narcissistic;
import std::io, std::sort, std::time::clock;

// Only 89 narcissistic numbers exist, 0 included, so the list never needs to grow.
struct Found
{
    ulong[89] numbers;
    int count;
}

fn void Found.add(&self, ulong n) @inline => self.numbers[self.count++] = n;

fn ulong int_pow(ulong base, int exponent)
{
    ulong result = 1;
    while (exponent-- > 0) result *= base;
    return result;
}

fn ulong[10] powers(int exponent)
{
    ulong[10] power;
    foreach (ulong d, &p : power) *p = int_pow(d, exponent);
    return power;
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
fn void by_division(int max_len, Found* found)
{
    for (int length = 1; length <= max_len; length++)
    {
        ulong[10] power = powers(length);
        ulong end = int_pow(10, length);
        for (ulong n = length == 1 ? 0 : end / 10; n < end; n++)
        {
            ulong total = 0;
            for (ulong rest = n; rest > 0; rest /= 10) total += power[rest % 10];
            if (total == n) found.add(n);
        }
    }
}

// Tests every number; reads the digits from its text and computes each power again.
fn void by_text(int max_len, Found* found)
{
    ulong end = int_pow(10, max_len);
    for (ulong n = 0; n < end; n++)
    {
        char[24] buffer;
        String text = (String)io::bprintf(&buffer, "%d", n)!!;
        ulong total = 0;
        foreach (c : text) total += int_pow((ulong)(c - '0'), (int)text.len);
        if (total == n) found.add(n);
    }
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
fn ulong tally_digit(int digit) @inline => digit == 0 ? 0 : 1UL << (4 * digit);

struct Search
{
    ulong[10] power;
    ulong[1000] tally_of;
    ulong low;  // the numbers with the right length: low <= n < high
    ulong high;
    Found* found;
}

// A sum is narcissistic when its own digits are the combination that made it.
fn void Search.check(&self, ulong total, ulong tally) @inline
{
    if (total < self.low || total >= self.high) return;
    ulong own = 0;
    for (ulong rest = total; rest > 0; rest /= 1000) own += self.tally_of[rest % 1000];
    if (own == tally) self.found.add(total);
}

// Adds `places` more digits, none larger than `digit`. This is a macro that calls itself, with `places` known at compile time
// ($), so the compiler turns the recursion into nested loops, one for each place.
macro void Search.extend(&self, int $places, int digit, ulong total, ulong tally)
{
    for (int d = digit; d >= 0; d--)
    {
        $if $places == 1:
            self.check(total + self.power[d], tally + tally_digit(d));
        $else
            self.extend($places - 1, d, total + self.power[d], tally + tally_digit(d));
        $endif
    }
}

// The tally and these loops, one set for each length, go up to this many digits.
const int MAX_LEN = 15;

// Tries each combination of digits once.
fn void by_combinations(int max_len, Found* found)
{
    assert(max_len <= MAX_LEN);
    Search s = { .found = found };
    foreach (int n, &t : s.tally_of) *t = tally_digit(n / 100) + tally_digit(n / 10 % 10) + tally_digit(n % 10);
    $for int $length = 1; $length <= MAX_LEN; $length++:
        if ($length <= max_len)
        {
            s.power = powers($length);
            s.high = int_pow(10, $length);
            s.low = $length == 1 ? 0 : s.high / 10;
            s.extend($length, 9, 0, 0);
        }
    $endfor
    sort::quicksort(found.numbers[:found.count]);
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
const int PARTS = 4;
const int PART_DIGITS = 15;
const int MAX_DIGITS = PARTS * PART_DIGITS;
const ulong PART_LIMIT = 1_000_000_000_000_000;

struct Sum
{
    ulong[PARTS] part;
}

// Returns this sum + times * power.
fn Sum Sum.plus(self, Sum* power, int times) @inline
{
    ulong carry = 0;
    for (int i = PARTS - 1; i >= 0; i--)
    {
        ulong value = self.part[i] + power.part[i] * (ulong)times + carry;
        carry = value / PART_LIMIT;
        self.part[i] = value % PART_LIMIT;
    }
    return self;
}

struct Fitting
{
    ulong[PART_DIGITS] unit;  // what one of each digit in a part is worth: 10^14 to 1
    Sum[10] power;
    ichar[10] count;
    int length;
    char[MAX_DIGITS][89] found;  // as text, with zeros in front
    int found_count;
}

fn int Fitting.digit_at(&self, Sum* sum, int place) @inline
{
    return (int)(sum.part[place / PART_DIGITS] / self.unit[place % PART_DIGITS] % 10);
}

// Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
// how often each digit is among them, and `small` how many of them are `digit` or less.
fn void Fitting.fill(&self, int digit, int places, Sum total, int fixed, ichar[10] seen, int small)
{
    Sum top = total.plus(&self.power[digit], places);
    int first = MAX_DIGITS - self.length;  // the place of the first digit; those before it must stay 0
    for (; fixed < MAX_DIGITS; fixed++)
    {
        int d = self.digit_at(&total, fixed);
        if (d != self.digit_at(&top, fixed)) break;
        if (fixed < first)
        {
            if (d != 0) return;
            continue;
        }
        if (d == 0 && fixed == first && self.length > 1) return;
        seen[d]++;
        if (d > digit ? seen[d] > self.count[d] : ++small > places) return;
    }
    if (fixed == MAX_DIGITS)  // the limits are equal, and every digit fits
    {
        foreach (int i, &c : self.found[self.found_count++]) *c = (char)('0' + self.digit_at(&total, i));
        return;
    }
    small -= seen[digit];
    for (int times = seen[digit]; times <= places - small; times++)
    {
        self.count[digit] = (ichar)times;
        self.fill(digit - 1, places - times, total.plus(&self.power[digit], times), fixed, seen, small);
    }
}

fn void Fitting.search(&self, int max_len)
{
    foreach (int i, &u : self.unit) *u = int_pow(10, PART_DIGITS - 1 - i);
    foreach (&p : self.power) p.part[PARTS - 1] = 1;
    for (self.length = 1; self.length <= max_len; self.length++)
    {
        foreach (int d, &p : self.power) *p = (Sum){}.plus(p, d);
        self.fill(9, self.length, {}, 0, {}, 0);
    }
    sort::quicksort(self.found[:self.found_count], fn int(char[MAX_DIGITS] a, char[MAX_DIGITS] b)
    {
        foreach (i, c : a) if (c != b[i]) return (int)c - (int)b[i];
        return 0;
    });
}

fn void report_fitting(int max_len)
{
    String name = "Combinations that still fit";
    Fitting f;
    Clock start = clock::now();
    f.search(max_len);
    double ms = (double)start.mark() / 1e6;
    io::printfn("%s, up to %d digits: %d found", name, max_len, f.found_count);
    foreach (i, &digits : f.found[:f.found_count])
    {
        String text = ((String)(*digits)[..]).trim_left("0");
        io::printf("%s%s", i == 0 ? "" : " ", text.len == 0 ? "0" : text);
    }
    io::printn();
    io::eprintfn("%s, up to %d digits: %.3f ms", name, max_len, ms);
}

alias SearchFn = fn void(int max_len, Found* found);

fn void report(String name, SearchFn search, int max_len)
{
    Found found;
    Clock start = clock::now();
    search(max_len, &found);
    double ms = (double)start.mark() / 1e6;
    io::printfn("%s, up to %d digits: %d found", name, max_len, found.count);
    foreach (i, n : found.numbers[:found.count]) io::printf("%s%d", i == 0 ? "" : " ", n);
    io::printn();
    io::eprintfn("%s, up to %d digits: %.3f ms", name, max_len, ms);
}

fn void main()
{
    report("Every number, by division", &by_division, 6);
    report("Every number, by text", &by_text, 6);
    report("Each combination of digits", &by_combinations, 6);
    report("Each combination of digits", &by_combinations, 15);
    report_fitting(15);
    report_fitting(60);
}
