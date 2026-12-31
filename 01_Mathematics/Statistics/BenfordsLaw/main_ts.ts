// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function generateFibonacci(n: number): bigint[] {
    const fib: bigint[] = [1n, 1n];
    for (let i = 2; i < n; i++) {
        fib.push(fib[i - 2] + fib[i - 1]);
    }
    return fib;
}

function main() {
    const numbers = generateFibonacci(1000);

    const firstDigits = new Array(10).fill(0);
    for (const number of numbers) {
        const numStr = number.toString();
        const firstDigit = parseInt(numStr[0], 10);
        firstDigits[firstDigit]++;
    }

    console.log(`${'digit'.padEnd(12)}${'actual'.padEnd(12)}${'expected'.padEnd(12)}`);
    for (let i = 1; i <= 9; i++) {
        const actual = firstDigits[i] / numbers.length;
        const expected = Math.log10(1 + 1 / i);
        console.log(`${i.toString().padEnd(12)}${actual.toFixed(6).padEnd(12)}${expected.toFixed(6).padEnd(12)}`);
    }
}

main();