#! deno run
import { log10, randomInt } from 'npm:mathjs';

const expected: number[] = Array.from({ length: 9 }, (_, i) => log10(1 + 1 / (i + 1)));

function* fib(): IterableIterator<number> {
    let a = 1, b = 1;
    while (true) {
        yield a;
        [a, b] = [b, a + b];
    }
}

function* powerOfThrees(): IterableIterator<number> {
    let k = 0;
    while (true) {
        yield 3 ** k;
        k++;
    }
}

function* heads(s: IterableIterator<number>): IterableIterator<number> {
    for (let a of s) {
        yield parseInt(String(a)[0]);
    }
}

function showDist(title: string, s: IterableIterator<number>): void {
    const c = new Map<number, number>();
    for (let num of s) {
        c.set(num, (c.get(num) || 0) + 1);
    }
    const size = Array.from(c.values()).reduce((acc, val) => acc + val, 0);
    const res = Array.from({ length: 9 }, (_, i) => (c.get(i + 1) || 0) / size);
    console.log(`\n${title} Benford's deviation`);
    res.forEach((r, i) => {
        console.log(`${(r * 100).toFixed(1)}% ${(expected[i] * 100).toFixed(1)}%  ${(Math.abs(r - expected[i]) * 100).toFixed(1)}%`);
    });
}

function* rand1000(): IterableIterator<number> {
    while (true) {
        yield randomInt(1, 9999);
    }
}

// Helper function to take a specific number of elements from a generator
function* take<T>(iter: IterableIterator<T>, n: number): IterableIterator<T> {
    let index = 0;
    for (let val of iter) {
        if (index >= n) {
            return;
        }
        yield val;
        index++;
    }
}

// Example usage:
// showDist("fibbed", take(heads(fib()), 1000));
// showDist("threes", take(heads(powerOfThrees()), 1000));
// showDist("random", take(heads(rand1000()), 10000));