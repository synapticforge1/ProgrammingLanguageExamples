//@ts-ignore
import * as crypto from 'node:crypto';

function getRandomInt(max: number): number {
    return Math.floor(crypto.randomInt(max));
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
    const f = "  %d        %d      %d     %s";
    let allAcceptable = true;
    Array.from(occurs.entries()).sort((a, b) => a[0] - b[0]).forEach(([k, v]) => {
        const error = Math.abs(v - expected);
        const acceptable = error <= maxError ? "Yes" : "No";
        if (acceptable === "No") allAcceptable = false;
        console.log(f, k, v, error, acceptable);
    });
    console.log(`\nAcceptable overall: ${allAcceptable ? "Yes" : "No"}`);
}

(function main(): void {
    checkDist(dice5, 1_000_000);
    console.log();
    checkDist(dice5, 100_000);
})()