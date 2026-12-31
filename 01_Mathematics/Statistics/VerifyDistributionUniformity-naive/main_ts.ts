// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the dice come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs, instead of crypto.randomInt.
// Changed: the counts and errors are padded to 5 characters, as in main_py.py.
const M = 2147483647;
let state = 1;

function getRandomInt(max: number): number {
    state = state * 48271 % M; // below 2^53, so exact
    return Math.floor(state * max / M);
}

function dice5(): number {
    return 1 + getRandomInt(5);
}

function checkDist(gen: () => number, nRepeats: number, tolerance: number = 0.5): void {
    const occurs: Map<number, number> = new Map();
    for (let i = 1; i <= nRepeats; i++) {
        const d = gen();
        occurs.set(d, (occurs.get(d) || 0) + 1);
    }
    const expected = Math.floor(nRepeats / occurs.size);
    const maxError = Math.floor(expected * tolerance / 100);
    console.log(`Repetitions = ${nRepeats}, Expected = ${expected}`);
    console.log(`Tolerance = ${tolerance}%, Max Error = ${maxError}\n`);
    console.log("Integer   Occurrences   Error  Acceptable");
    const f = "  %d        %s      %s     %s";
    let allAcceptable = true;
    Array.from(occurs.entries()).sort((a, b) => a[0] - b[0]).forEach(([k, v]) => {
        const error = Math.abs(v - expected);
        const acceptable = error <= maxError ? "Yes" : "No";
        if (acceptable === "No") allAcceptable = false;
        console.log(f, k, String(v).padStart(5), String(error).padStart(5), acceptable);
    });
    console.log(`\nAcceptable overall: ${allAcceptable ? "Yes" : "No"}`);
}

(function main(): void {
    checkDist(dice5, 1_000_000);
    console.log();
    checkDist(dice5, 100_000);
})()