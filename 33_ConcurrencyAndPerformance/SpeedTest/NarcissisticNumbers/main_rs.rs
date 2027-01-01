---
[dependencies]
---
// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
use std::ops::Range;
use std::time::Instant;

fn powers(exponent: u32) -> [u64; 10] {
    std::array::from_fn(|d| (d as u64).pow(exponent))
}

// The numbers with this many digits; 0 counts as a number with one digit.
fn numbers_with(length: u32) -> Range<u64> {
    let first = if length == 1 { 0 } else { 10u64.pow(length - 1) };
    first..10u64.pow(length)
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
fn by_division(max_len: u32) -> Vec<u64> {
    let mut found = Vec::new();
    for length in 1..=max_len {
        let power = powers(length);
        for n in numbers_with(length) {
            let (mut rest, mut total) = (n, 0);
            while rest > 0 {
                total += power[(rest % 10) as usize];
                rest /= 10;
            }
            if total == n {
                found.push(n);
            }
        }
    }
    found
}

// Tests every number; reads the digits from its text and computes each power again.
fn by_text(max_len: u32) -> Vec<u64> {
    let is_narcissistic = |n: &u64| {
        let text = n.to_string();
        let length = text.len() as u32;
        text.bytes().map(|c| u64::from(c - b'0').pow(length)).sum::<u64>() == *n
    };
    (0..10u64.pow(max_len)).filter(is_narcissistic).collect()
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
const fn tally_digit(digit: usize) -> u64 {
    if digit == 0 { 0 } else { 1 << (4 * digit) }
}

// Made by the compiler.
static TALLY_OF: [u64; 1000] = {
    let mut table = [0; 1000];
    let mut n = 0;
    while n < 1000 {
        table[n] = tally_digit(n / 100) + tally_digit(n / 10 % 10) + tally_digit(n % 10);
        n += 1;
    }
    table
};

struct Search {
    power: [u64; 10],
    range: Range<u64>,
    found: Vec<u64>,
}

impl Search {
    // A sum is narcissistic when its own digits are the combination that made it.
    fn check(&mut self, total: u64, tally: u64) {
        if !self.range.contains(&total) {
            return;
        }
        let (mut rest, mut own) = (total, 0);
        while rest > 0 {
            own += TALLY_OF[(rest % 1000) as usize];
            rest /= 1000;
        }
        if own == tally {
            self.found.push(total);
        }
    }

    // Adds `places` more digits, none larger than `digit`. The last place skips the call for each combination.
    fn extend(&mut self, places: u32, digit: usize, total: u64, tally: u64) {
        for d in (0..=digit).rev() {
            let (total, tally) = (total + self.power[d], tally + tally_digit(d));
            if places == 1 {
                self.check(total, tally);
            } else {
                self.extend(places - 1, d, total, tally);
            }
        }
    }
}

// Tries each combination of digits once.
fn by_combinations(max_len: u32) -> Vec<u64> {
    let mut found = Vec::new();
    for length in 1..=max_len {
        let mut search = Search { power: powers(length), range: numbers_with(length), found };
        search.extend(length, 9, 0, 0);
        found = search.found;
    }
    found.sort_unstable();
    found
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
const PARTS: usize = 4;
const PART_DIGITS: usize = 15;
const MAX_DIGITS: usize = PARTS * PART_DIGITS;
const PART_LIMIT: u64 = 10u64.pow(PART_DIGITS as u32);

// What one of each digit in a part is worth: 10^14 to 1. Made by the compiler.
static UNIT: [u64; PART_DIGITS] = {
    let mut table = [1; PART_DIGITS];
    let mut i = PART_DIGITS - 1;
    while i > 0 {
        table[i - 1] = table[i] * 10;
        i -= 1;
    }
    table
};

#[derive(Clone, Copy, Default)]
struct Sum([u64; PARTS]);

impl Sum {
    // This sum + times * power.
    fn plus(mut self, power: &Sum, times: usize) -> Sum {
        let mut carry = 0;
        for (part, p) in self.0.iter_mut().zip(&power.0).rev() {
            let value = *part + p * times as u64 + carry;
            carry = value / PART_LIMIT;
            *part = value % PART_LIMIT;
        }
        self
    }

    fn digit_at(&self, place: usize) -> usize {
        (self.0[place / PART_DIGITS] / UNIT[place % PART_DIGITS] % 10) as usize
    }
}

struct Fitting {
    power: [Sum; 10],
    count: [u8; 10],
    length: usize,
    found: Vec<String>, // with zeros in front, so that sorting texts sorts numbers
}

impl Fitting {
    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    fn fill(&mut self, digit: usize, places: usize, total: Sum, mut fixed: usize, mut seen: [u8; 10], mut small: usize) {
        let top = total.plus(&self.power[digit], places);
        let first = MAX_DIGITS - self.length; // the place of the first digit; those before it must stay 0
        while fixed < MAX_DIGITS {
            let d = total.digit_at(fixed);
            if d != top.digit_at(fixed) {
                break;
            }
            if fixed < first {
                if d != 0 {
                    return;
                }
            } else {
                if d == 0 && fixed == first && self.length > 1 {
                    return;
                }
                seen[d] += 1;
                if d <= digit {
                    small += 1;
                }
                if small > places || (d > digit && seen[d] > self.count[d]) {
                    return;
                }
            }
            fixed += 1;
        }
        if fixed == MAX_DIGITS {
            // The limits are equal, and every digit fits.
            self.found.push(total.0.iter().map(|part| format!("{part:015}")).collect());
            return;
        }
        let least = seen[digit] as usize;
        small -= least;
        for times in least..=places - small {
            self.count[digit] = times as u8;
            self.fill(digit - 1, places - times, total.plus(&self.power[digit], times), fixed, seen, small);
        }
    }
}

fn by_fitting(max_len: u32) -> Vec<String> {
    let mut f = Fitting { power: [Sum([0, 0, 0, 1]); 10], count: [0; 10], length: 0, found: Vec::new() };
    for length in 1..=max_len as usize {
        f.length = length;
        for (d, p) in f.power.iter_mut().enumerate() {
            *p = Sum::default().plus(p, d);
        }
        f.fill(9, length, Sum::default(), 0, [0; 10], 0);
    }
    f.found.sort_unstable();
    let (zeros, last) = (|c| c == '0', MAX_DIGITS - 1);
    f.found.iter().map(|text| text[..last].trim_start_matches(zeros).to_string() + &text[last..]).collect()
}

fn report<T: ToString>(name: &str, search: fn(u32) -> Vec<T>, max_len: u32) {
    let start = Instant::now();
    let found = search(max_len);
    let ms = start.elapsed().as_secs_f64() * 1000.0;
    println!("{name}, up to {max_len} digits: {} found", found.len());
    println!("{}", found.iter().map(T::to_string).collect::<Vec<_>>().join(" "));
    eprintln!("{name}, up to {max_len} digits: {ms:.3} ms");
}

fn main() {
    report("Every number, by division", by_division, 6);
    report("Every number, by text", by_text, 6);
    report("Each combination of digits", by_combinations, 6);
    report("Each combination of digits", by_combinations, 15);
    report("Combinations that still fit", by_fitting, 15);
    report("Combinations that still fit", by_fitting, 60);
}
