// Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: a blank line before the second heading, the power and root print with commas (a commatize helper) and three spaces before the last column, so the output matches main_py.py.
// @ts-ignore
import bigInt from 'npm:big-integer@1.6.52';

function commatize(s: string): string {
    return s.replace(/\B(?=(\d{3})+$)/g, ",");
}

function isqrt(x: bigInt.BigInteger): bigInt.BigInteger {
    if (x.lt(bigInt.zero)) {
        throw new Error("Argument cannot be negative");
    }
    let q = bigInt.one;
    while (q.leq(x)) {
        q = q.shiftLeft(2);
    }
    let z = x;
    let r = bigInt.zero;
    while (q.gt(bigInt.one)) {
        q = q.shiftRight(2);
        let t = z;
        t = t.minus(r);
        t = t.minus(q);
        r = r.shiftRight(1);
        if (t.geq(bigInt.zero)) {
            z = t;
            r = r.plus(q);
        }
    }
    return r;
}

(function main() {
    console.log("The integer square root of integers from 0 to 65 are:");
    let output = "";
    for (let i = 0; i <= 65; i++) {
        output += `${isqrt(bigInt(i))} `;
    }
    console.log(output);

    console.log("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:");
    console.log("power                                    7 ^ power                                                 integer square root");
    console.log("----- --------------------------------------------------------------------------------- -----------------------------------------");
    let pow7 = bigInt(7);
    const bi49 = bigInt(49);
    for (let i = 1; i <= 73; i += 2) {
        console.log(`${i.toString().padStart(2)} ${commatize(pow7.toString()).padStart(84)}   ${commatize(isqrt(pow7).toString()).padStart(41)}`);
        pow7 = pow7.multiply(bi49);
    }
}).call(this)
