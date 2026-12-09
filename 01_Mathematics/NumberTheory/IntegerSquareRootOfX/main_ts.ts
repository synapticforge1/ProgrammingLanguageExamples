// @ts-ignore
import bigInt from 'npm:big-integer';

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

    console.log("The integer square roots of powers of 7 from 7^1 up to 7^73 are:");
    console.log("power                                    7 ^ power                                                 integer square root");
    console.log("----- --------------------------------------------------------------------------------- -----------------------------------------");
    let pow7 = bigInt(7);
    const bi49 = bigInt(49);
    for (let i = 1; i <= 73; i += 2) {
        console.log(`${i.toString().padStart(2)} ${pow7.toString().padStart(84)} ${isqrt(pow7).toString().padStart(41)}`);
        pow7 = pow7.multiply(bi49);
    }
}).call(this)