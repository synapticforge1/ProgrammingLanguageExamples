// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
// Note: `valac` builds without optimization unless told to; build a speed test with `-X -O2`.

// Vala has no power operator, and Math.pow works on floats.
int64 power (int64 number, int exponent) {
    int64 result = 1;
    for (int i = 0; i < exponent; i++) result *= number;
    return result;
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
int64[] by_division (int max_len) {
    int64[] found = {};
    for (int length = 1; length <= max_len; length++) {
        int64 powers[10];
        for (int d = 0; d < 10; d++) powers[d] = power (d, length);
        int64 end = power (10, length);
        for (int64 n = length == 1 ? 0 : end / 10; n < end; n++) {
            int64 total = 0;
            for (int64 rest = n; rest > 0; rest /= 10) total += powers[rest % 10];
            if (total == n) found += n;
        }
    }
    return found;
}

// Tests every number; reads the digits from its text and computes each power again.
int64[] by_text (int max_len) {
    int64[] found = {};
    int64 end = power (10, max_len);
    for (int64 n = 0; n < end; n++) {
        string text = n.to_string ();
        int length = text.length;  // string.length is a strlen: read it once
        int64 total = 0;
        for (int i = 0; i < length; i++) total += power (text[i] - '0', length);
        if (total == n) found += n;
    }
    return found;
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, a step chooses how often one digit occurs, and the ten digit counts are packed into one uint64, 4 bits each.
// A table gives the packed counts of three digits at once, so the check is a few additions and one comparison.
class Combinations {
    const int WIDTH = 15;      // every sum is read as 15 digits, with zeros in front
    uint64 counts_of[1000];    // the packed digit counts of 000 to 999
    int64 powers[10];
    int length;
    int64[] found = {};

    static uint64 one (int digit) {
        return (uint64) 1 << (4 * digit);
    }

    public int64[] search (int max_len) {
        for (int i = 0; i < 1000; i++) counts_of[i] = one (i % 10) + one (i / 10 % 10) + one (i / 100);
        for (length = 1; length <= max_len; length++) {
            for (int d = 0; d < 10; d++) powers[d] = power (d, length);
            extend (length, 9, 0, WIDTH - length);
        }
        sort (found);
        return found;
    }

    // Fills `places` more places with the digits from `digit` down to 0.
    void extend (int places, int digit, int64 total, uint64 counts) {
        int64 value = powers[digit];
        uint64 step = one (digit);
        for (int left = places; left >= 0; left--) {
            // After the ones, the places that are left hold zeros, which add nothing to the sum.
            if (digit == 1) check (total, counts + left);
            else extend (left, digit - 1, total, counts);
            total += value;
            counts += step;
        }
    }

    void check (int64 total, uint64 counts) {
        int64 low = total % 1000000000, high = total / 1000000000;
        uint64 own = counts_of[low % 1000] + counts_of[low / 1000 % 1000] + counts_of[low / 1000000]
            + counts_of[high % 1000] + counts_of[high / 1000 % 1000];
        // The counts include the zeros in front, so the length is tested too.
        if (own == counts && total.to_string ().length == length) found += total;
    }

    // Insertion sort: the list is short, and GLib's sort would need a comparison function.
    static void sort (int64[] a) {
        for (int i = 1; i < a.length; i++) {
            int64 number = a[i];
            int j = i;
            for (; j > 0 && a[j - 1] > number; j--) a[j] = a[j - 1];
            a[j] = number;
        }
    }
}

int64[] by_combinations (int max_len) {
    return new Combinations ().search (max_len);
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
struct Sum {
    uint64 part[4];
}

class Fitting {
    const int PARTS = 4;
    const int PART_DIGITS = 15;
    const int MAX_DIGITS = 60;
    const uint64 PART_LIMIT = 1000000000000000;

    uint64 unit[15];  // what one of each digit in a part is worth: 10^14 to 1
    Sum powers[10];
    int count[10];
    int seen[110];    // a row of ten for each digit
    int length;
    string[] found = {};

    // Sets result to sum + times * power.
    static void add (ref Sum sum, ref Sum power, int times, ref Sum result) {
        uint64 carry = 0;
        for (int i = PARTS - 1; i >= 0; i--) {
            uint64 value = sum.part[i] + power.part[i] * times + carry;
            carry = value / PART_LIMIT;
            result.part[i] = value % PART_LIMIT;
        }
    }

    int digit_at (ref Sum sum, int place) {
        return (int) (sum.part[place / PART_DIGITS] / unit[place % PART_DIGITS] % 10);
    }

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` has
    // a row that says how often each digit is among them, and `small` how many of them are `digit` or less.
    void fill (int digit, int places, ref Sum total, int already_fixed, int already_small) {
        Sum top = Sum ();
        add (ref total, ref powers[digit], places, ref top);
        int row = digit * 10;
        for (int d = 0; d < 10; d++) seen[row + d] = seen[row + 10 + d];
        int first = MAX_DIGITS - length;  // the place of the first digit; those before it must stay 0
        int place = already_fixed;
        int small = already_small;
        for (; place < MAX_DIGITS; place++) {
            int d = digit_at (ref total, place);
            if (d != digit_at (ref top, place)) break;
            if (place < first) {
                if (d != 0) return;
                continue;
            }
            if (d == 0 && place == first && length > 1) return;
            seen[row + d]++;
            if (d > digit) {
                if (seen[row + d] > count[d]) return;
            } else if (++small > places) {
                return;
            }
        }
        if (place == MAX_DIGITS) {  // the limits are equal, and every digit fits
            add_found (ref total);
            return;
        }
        int least = seen[row + digit];
        small -= least;
        Sum next = Sum ();
        for (int times = least; times <= places - small; times++) {
            count[digit] = times;
            add (ref total, ref powers[digit], times, ref next);
            fill (digit - 1, places - times, ref next, place, small);
        }
    }

    // Keeps the texts in order. All have 60 digits, with zeros in front, so the order of the texts is that of the numbers.
    void add_found (ref Sum total) {
        var text = new StringBuilder ();
        for (int i = 0; i < MAX_DIGITS; i++) text.append_c ((char) ('0' + digit_at (ref total, i)));
        found += text.str;
        for (int i = found.length - 1; i > 0 && strcmp (found[i - 1], found[i]) > 0; i--) {
            string larger = found[i - 1];
            found[i - 1] = found[i];
            found[i] = larger;
        }
    }

    public string[] search (int max_len) {
        for (int i = 0; i < PART_DIGITS; i++) unit[i] = power (10, PART_DIGITS - 1 - i);
        Sum zero = Sum (), one = Sum ();
        one.part[PARTS - 1] = 1;
        for (int d = 0; d < 10; d++) {
            // Note (Vala 0.56): `powers[d].part[3] = 1` would change a copy of the struct, without a warning.
            powers[d] = one;
            seen[100 + d] = 0;
        }
        for (length = 1; length <= max_len; length++) {
            for (int d = 0; d < 10; d++) add (ref zero, ref powers[d], d, ref powers[d]);
            fill (9, length, ref zero, 0, 0);
        }
        string[] texts = {};
        foreach (unowned string text in found) {
            int zeros = 0;
            while (zeros < MAX_DIGITS - 1 && text[zeros] == '0') zeros++;
            texts += text.substring (zeros);
        }
        return texts;
    }
}

string[] by_fitting (int max_len) {
    return new Fitting ().search (max_len);
}

string[] texts (int64[] numbers) {
    string[] result = {};
    foreach (int64 n in numbers) result += n.to_string ();
    return result;
}

delegate string[] Search (int max_len);

void report (string name, Search search, int max_len) {
    var timer = new Timer ();
    string[] found = search (max_len);
    timer.stop ();
    print ("%s, up to %d digits: %d found
", name, max_len, found.length);
    print ("%s
", string.joinv (" ", found));
    stderr.printf ("%s, up to %d digits: %.3f ms
", name, max_len, timer.elapsed () * 1000.0);
}

void main () {
    report ("Every number, by division", (n) => { return texts (by_division (n)); }, 6);
    report ("Every number, by text", (n) => { return texts (by_text (n)); }, 6);
    report ("Each combination of digits", (n) => { return texts (by_combinations (n)); }, 6);
    report ("Each combination of digits", (n) => { return texts (by_combinations (n)); }, 15);
    report ("Combinations that still fit", by_fitting, 15);
    report ("Combinations that still fit", by_fitting, 60);
}
