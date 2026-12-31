// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { Decimal } from 'npm:decimal.js@10.4.3';

Decimal.set({ precision: 55 });

function sqrt2(n: number): [Decimal, Decimal] {
    return n > 0 ? [new Decimal(2), new Decimal(1)] : [new Decimal(1), new Decimal(1)];
}

function napier(n: number): [Decimal, Decimal] {
    return n > 0 ? [new Decimal(n), new Decimal(n > 1 ? n - 1 : 1)] : [new Decimal(2), new Decimal(1)];
}

function pi(n: number): [Decimal, Decimal] {
    const term = 2 * n - 1;
    return n > 0 ? [new Decimal(6), new Decimal(term * term)] : [new Decimal(3), new Decimal(term * term)];
}

function calc(f: (n: number) => [Decimal, Decimal], n: number): Decimal {
    let temp = new Decimal(0);

    for (let ni = n; ni >= 1; ni--) {
        const [a, b] = f(ni);
        temp = b.div(a.plus(temp));
    }

    const [a0, _] = f(0);
    return a0.plus(temp);
}

(function main() {
    console.log("sqrt(2) ~ " + calc(sqrt2, 200).toFixed(50));
    console.log("e       ~ " + calc(napier, 200).toFixed(50));
    console.log("pi      ~ " + calc(pi, 200).toFixed(50));
})();