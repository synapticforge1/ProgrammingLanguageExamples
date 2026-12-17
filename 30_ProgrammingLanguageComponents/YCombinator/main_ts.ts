// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import process from "node:process";

type Func<T, R> = (arg: T) => R;

class RecursiveFunc<T, R> {
    constructor(public p: (r: RecursiveFunc<T, R>) => Func<T, R>) {}
}

function y<T, R>(f: (func: Func<T, R>) => Func<T, R>): Func<T, R> {
    const rec = new RecursiveFunc<T, R>(r => f(x => r.p(r)(x)));
    return rec.p(rec);
}

const fac = (f: Func<number, number>): Func<number, number> => 
    (x: number) => x <= 1 ? 1 : x * f(x - 1);

const fib = (f: Func<number, number>): Func<number, number> => 
    (x: number) => x <= 2 ? 1 : f(x - 1) + f(x - 2);

(function main() {
    process.stdout.write("Factorial(1..10)   : ");
    for (let i = 1; i <= 10; i++) process.stdout.write(`${y(fac)(i)}  `);
    process.stdout.write("\nFibonacci(1..10)   : ");
    for (let i = 1; i <= 10; i++) process.stdout.write(`${y(fib)(i)}  `);
    console.log();
})()