// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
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
}
