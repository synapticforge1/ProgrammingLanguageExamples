#! deno run
import { Decimal } from 'npm:decimal.js';

function calc(fun: (n: number) => [number, number], n: number): Decimal {
    let temp: Decimal = new Decimal("0.0");
    for (let ni = n + 1; ni > 0; ni--) {
        const [a, b] = fun(ni);
        temp = new Decimal(b).div(new Decimal(a).add(temp));
    }
    return new Decimal(fun(0)[0]).add(temp);
}

function fsqrt2(n: number): [number, number] {
    return [n > 0 ? 2 : 1, 1];
}

function fnapier(n: number): [number, number] {
    return [n > 0 ? n : 2, n > 1 ? n - 1 : 1];
}

function fpi(n: number): [number, number] {
    return [n > 0 ? 6 : 3, (2 * n - 1) ** 2];
}

Decimal.set({ precision: 50 });
console.log(calc(fsqrt2, 200).toString());
console.log(calc(fnapier, 200).toString());
console.log(calc(fpi, 200).toString());


