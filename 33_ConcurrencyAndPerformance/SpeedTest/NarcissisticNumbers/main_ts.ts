// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
// A number here is a 64-bit float. It holds every whole number below 2^53 exactly, and the largest sum, 15 * 9^15, is below
// that. `| 0` would cut a sum to 32 bits, so Math.floor does the integer division.

// Multiplies whole numbers, which stays exact; `**` is a floating-point power.
function power(base: number, exponent: number): number {
    let result = 1;
    for (let i = 0; i < exponent; i++) result *= base;
    return result;
}

const digitPowers = (length: number): number[] => Array.from({ length: 10 }, (_, d) => power(d, length));

// Tests every number; takes the digits off with division and looks their powers up in a table.
function byDivision(maxLen: number): number[] {
    const found: number[] = [];
    for (let length = 1; length <= maxLen; length++) {
        const powers = digitPowers(length);
        const end = power(10, length);
        for (let n = length === 1 ? 0 : end / 10; n < end; n++) {
            let total = 0;
            for (let rest = n; rest > 0; rest = Math.floor(rest / 10)) total += powers[rest % 10];
            if (total === n) found.push(n);
        }
    }
    return found;
}

// Tests every number; reads the digits from its text and computes each power again.
function byText(maxLen: number): number[] {
    const found: number[] = [];
    const end = power(10, maxLen);
    for (let n = 0; n < end; n++) {
        const text = String(n);
        let total = 0;
        for (const c of text) total += power(Number(c), text.length);
        if (total === n) found.push(n);
    }
    return found;
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one number: `d` counts as 16^d, so the
// counts never mix. A table gives the counts of three digits at a time, so the check is five additions and one comparison.
function byCombinations(maxLen: number): number[] {
    const MAX_LENGTH = 15; // the largest count below 16
    const one = Array.from({ length: 10 }, (_, d) => power(16, d)); // the digit d, counted once
    const countsOf = Float64Array.from({ length: 1000 }, (_, i) =>
        one[Math.floor(i / 100)] + one[Math.floor(i / 10) % 10] + one[i % 10]);
    const found: number[] = [];
    let powers: number[] = [];
    let low = 0, high = 0; // the sums with the right number of digits: low <= total < high

    function check(total: number, counts: number): void {
        if (total < low || total >= high) return;
        let seen = 0, rest = total;
        for (let i = 0; i < MAX_LENGTH; i += 3) {
            const next = Math.floor(rest / 1000);
            seen += countsOf[rest - next * 1000]; // rest % 1000 is much slower on numbers above 32 bits
            rest = next;
        }
        if (seen === counts) found.push(total);
    }

    // Fills `places` more places with the digits from `digit` down to 0.
    function extend(digit: number, places: number, total: number, counts: number): void {
        if (digit === 0) {
            check(total, counts + places); // zeros add nothing to the sum
            return;
        }
        for (let left = places; left >= 0; left--) {
            extend(digit - 1, left, total, counts);
            total += powers[digit];
            counts += one[digit];
        }
    }

    for (let length = 1; length <= maxLen; length++) {
        powers = digitPowers(length);
        high = power(10, length);
        low = length === 1 ? 0 : high / 10;
        extend(9, length, 0, MAX_LENGTH - length); // the check always reads 15 digits, so count the leading zeros too
    }
    return found.sort((a, b) => a - b);
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for one number, so it is kept in five parts of 12 digits, the highest part first.
// A part times 60 is then still far below 2^53.
const PARTS = 5, PART_DIGITS = 12, MAX_DIGITS = PARTS * PART_DIGITS, PART_LIMIT = 1e12;

// What one of each digit in half a part is worth.
const UNIT = [100000, 10000, 1000, 100, 10, 1];

// Sets result to sum + times * power.
function add(sum: Float64Array, powers: Float64Array, times: number, result: Float64Array): void {
    let carry = 0;
    for (let i = PARTS - 1; i >= 0; i--) {
        const value = sum[i] + powers[i] * times + carry;
        carry = Math.floor(value / PART_LIMIT);
        result[i] = value - carry * PART_LIMIT;
    }
}

function digitAt(sum: Float64Array, place: number): number {
    // Half a part fits in 32 bits, and there `| 0` and % are fast.
    const part = sum[(place / PART_DIGITS) | 0], i = place % PART_DIGITS;
    const half = i < 6 ? (part / 1e6) | 0 : part - Math.floor(part / 1e6) * 1e6;
    return ((half / UNIT[i % 6]) | 0) % 10;
}

function byFitting(maxLen: number): string[] {
    const rows = (count: number) => Array.from({ length: count }, () => new Float64Array(PARTS));
    const powers = rows(10);
    // One row for each digit, made once, so that the search creates no objects.
    const totals = rows(10), tops = rows(10);
    const seenBefore = Array.from({ length: 11 }, () => new Int32Array(10));
    const count = new Int32Array(10);
    const found: string[] = []; // with zeros in front, so that sorting texts sorts numbers
    let length = 0;

    // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
    // how often each digit is among them, and `small` how many of them are `digit` or less.
    // The sum so far is in totals[digit].
    function fill(digit: number, places: number, fixed: number, small: number): void {
        const total = totals[digit], top = tops[digit], seen = seenBefore[digit];
        add(total, powers[digit], places, top);
        seen.set(seenBefore[digit + 1]);
        const first = MAX_DIGITS - length; // the place of the first digit; those before it must stay 0
        for (; fixed < MAX_DIGITS; fixed++) {
            const d = digitAt(total, fixed);
            if (d !== digitAt(top, fixed)) break;
            if (fixed < first) {
                if (d !== 0) return;
                continue;
            }
            if (d === 0 && fixed === first && length > 1) return;
            seen[d]++;
            if (d > digit ? seen[d] > count[d] : ++small > places) return;
        }
        if (fixed === MAX_DIGITS) { // the limits are equal, and every digit fits
            found.push(Array.from(total, part => String(part).padStart(PART_DIGITS, "0")).join(""));
            return;
        }
        small -= seen[digit];
        for (let times = seen[digit]; times <= places - small; times++) {
            count[digit] = times;
            add(total, powers[digit], times, totals[digit - 1]);
            fill(digit - 1, places - times, fixed, small);
        }
    }

    const zero = new Float64Array(PARTS);
    for (const p of powers) p[PARTS - 1] = 1;
    for (length = 1; length <= maxLen; length++) {
        powers.forEach((p, d) => add(zero, p, d, p));
        fill(9, length, 0, 0);
    }
    return found.sort().map(text => text.replace(/^0+(?=.)/, ""));
}

function report(name: string, search: (maxLen: number) => (number | string)[], maxLen: number): void {
    const start = performance.now();
    const found = search(maxLen);
    const ms = performance.now() - start;
    console.log(`${name}, up to ${maxLen} digits: ${found.length} found`);
    console.log(found.join(" "));
    console.error(`${name}, up to ${maxLen} digits: ${ms.toFixed(3)} ms`);
}

report("Every number, by division", byDivision, 6);
report("Every number, by text", byText, 6);
report("Each combination of digits", byCombinations, 6);
report("Each combination of digits", byCombinations, 15);
report("Combinations that still fit", byFitting, 15);
report("Combinations that still fit", byFitting, 60);
