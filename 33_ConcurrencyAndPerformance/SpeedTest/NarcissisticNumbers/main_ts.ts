// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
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

function report(name: string, search: (maxLen: number) => number[], maxLen: number): void {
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
