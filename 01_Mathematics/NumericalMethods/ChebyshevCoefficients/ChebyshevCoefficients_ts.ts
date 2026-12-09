#! deno run
import * as math from 'npm:mathjs';

function test_func(x: number): number {
    return Math.cos(x);
}

function mapper(x: number, min_x: number, max_x: number, min_to: number, max_to: number): number {
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
}

function cheb_coef(func: (x: number) => number, n: number, min: number, max: number): number[] {
    let coef: number[] = new Array(n).fill(0.0);
    for (let i = 0; i < n; i++) {
        let f = func(mapper(Math.cos(math.pi * (i + 0.5) / n), -1, 1, min, max)) * 2 / n;
        for (let j = 0; j < n; j++) {
            coef[j] += f * Math.cos(math.pi * j * (i + 0.5) / n);
        }
    }
    return coef;
}

function cheb_approx(x: number, n: number, min: number, max: number, coef: number[]): number {
    let a = 1;
    let b = mapper(x, min, max, -1, 1);
    let c = NaN;
    let res = coef[0] / 2 + coef[1] * b;
    x = 2 * b;
    let i = 2;
    while (i < n) {
        c = x * b - a;
        res = res + coef[i] * c;
        [a, b] = [b, c];
        i += 1;
    }
    return res;
}

function main(): void {
    const N = 10;
    const min = 0;
    const max = 1;
    let c = cheb_coef(test_func, N, min, max);
    console.log("Coefficients:");
    for (let i = 0; i < N; i++) {
        console.log(`\t${c[i].toPrecision(2)}`);
    }
    console.log("\n\nApproximation:\n\t x \t func(x) \t approx \t diff");
    for (let i = 0; i < 20; i++) {
        let x = mapper(i, 0.0, 20.0, min, max);
        let f = test_func(x);
        let approx = cheb_approx(x, N, min, max, c);
        console.log(`\t${x.toFixed(3)} \t${f.toPrecision(10)} \t${approx.toPrecision(10)} \t${(approx - f).toExponential(2)}`);
    }
}

main();