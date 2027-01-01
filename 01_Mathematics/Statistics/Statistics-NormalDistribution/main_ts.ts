// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the values come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, u = state / 2147483647) instead of d3-random. Box-Muller turns each pair u1, u2 into two values: mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Changed (D74): mean, stddev, max and min print with 9 decimals instead of all digits; later ones depend on the order of the additions and on the math library.
// Native support: none in JavaScript; the d3-random package has randomNormal.

let state = 1;

// The next uniform value; it is never 0, so its logarithm is safe (state * 48271 stays below 2^53, so it is exact)
function uniform(): number {
    state = state * 48271 % 2147483647;
    return state / 2147483647;
}

(function main(): void {
    const mean: number = 50;
    const stddev: number = 4;
    const size: number = 100000;
    
    const data: number[] = [];
    while (data.length < size) {
        const r = stddev * Math.sqrt(-2 * Math.log(uniform()));
        const angle = 2 * Math.PI * uniform();
        data.push(mean + r * Math.cos(angle));
        data.push(mean + r * Math.sin(angle));
    }

    const mn: number = data.reduce((sum, value) => sum + value, 0) / size;
    const sd: number = Math.sqrt(
        data.reduce((sum, value) => sum + value * value, 0) / size -
        Math.pow(data.reduce((sum, value) => sum + value, 0) / size, 2)
    );

    // Note (Node 22, Bun 1.5): Math.max(...data) passes every value as an argument; too many overflow the stack, in Node at 120,000.
    console.log(`Sample mean = ${mn.toFixed(9)}; Stddev = ${sd.toFixed(9)}; max = ${Math.max(...data).toFixed(9)}; min = ${Math.min(...data).toFixed(9)} for ${size} values`);

    // Histogram calculation
    const binCount = 50;
    const min = Math.min(...data);
    const max = Math.max(...data);
    const binWidth = (max - min) / binCount;
    const bins = Array(binCount).fill(0);

    data.forEach(value => {
        const binIndex = Math.min(Math.floor((value - min) / binWidth), binCount - 1);
        bins[binIndex]++;
    });

    console.log("Histogram data:");
    bins.forEach((count, index) => {
        const binStart = min + index * binWidth;
        const binEnd = binStart + binWidth;
        console.log(`Bin ${index + 1}: [${binStart.toFixed(2)}, ${binEnd.toFixed(2)}] Count: ${count}`);
    });
})()
