// @ts-ignore
import { randomInt } from 'node:crypto';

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
    console.log(oneOfNTest());
})()