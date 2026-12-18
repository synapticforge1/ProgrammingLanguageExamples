// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the shared Park-Miller minstd generator (state starts at 1, state * 48271 mod 2147483647) replaces the language RNG, so every language prints the same counts.
// Changed: the result prints on one line as [a, b, ...] (console.log wraps a long array over several lines).

// Park-Miller "minstd" generator, the same in every language: state starts at 1.
let state = 1;

function randomInt(n: number): number {
    if (n === 1) return 0;
    state = (state * 48271) % 2147483647;
    return state % n;
}

function oneOfN<T>(lines: Iterable<T>): T | null {
    let choice: T | null = null;
    let i = 0;
    for (const line of lines) {
        if (randomInt(i + 1) === 0) {
            choice = line;
        }
        i++;
    }
    return choice;
}

function oneOfNTest(n: number = 10, trials: number = 1000000): number[] {
    const bins: number[] = new Array(n).fill(0);
    if (n) {
        for (let i = 0; i < trials; i++) {
            const result = oneOfN(Array.from({ length: n }, (_, i) => i));
            if (result !== null) {
                bins[result]++;
            }
        }
    }
    return bins;
}

(function main() {
    console.log("[" + oneOfNTest().join(", ") + "]");
})()
