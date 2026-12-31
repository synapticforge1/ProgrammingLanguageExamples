// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function primeFactors(n: number): number[] {
    const factors: number[] = [];
    if (n < 2) return factors;

    const inc: number[] = [4, 2, 4, 2, 4, 6, 2, 6];
    while (n % 2 === 0) {
        factors.push(2);
        n /= 2;
    }
    while (n % 3 === 0) {
        factors.push(3);
        n /= 3;
    }
    while (n % 5 === 0) {
        factors.push(5);
        n /= 5;
    }
    let k = 7;
    let i = 0;
    while (k * k <= n) {
        if (n % k === 0) {
            factors.push(k);
            n /= k;
        } else {
            k += inc[i];
            i = (i + 1) % 8;
        }
    }
    if (n > 1) factors.push(n);
    return factors;
}

function D(n: number): number {
    if (n < 0) return -D(-n);
    if (n < 2) return 0;
    let factors: number[];
    if (n < 1e19) {
        factors = primeFactors(Math.floor(n));
    } else {
        const g = Math.floor(n / 100);
        factors = primeFactors(g);
        factors.push(...[2, 2, 5, 5]);
    }
    const length = factors.length;
    if (length === 1) return 1;
    if (length === 2) return factors[0] + factors[1];
    const d = n / factors[0];
    return D(d) * factors[0] + d;
}

const ad: number[] = new Array(200).fill(0);
for (let n = -99; n <= 100; n++) {
    ad[n + 99] = Math.floor(D(n));
}

for (let n = 0; n < 200; n++) {
    process.stdout.write(ad[n].toString().padStart(4) + " ");
    if ((n + 1) % 10 === 0) console.log();
}

console.log();
let pow = 1;
for (let m = 1; m <= 20; m++) {
    pow *= 10;
    console.log(`D(10^${m.toString().padStart(2)}) / 7 = ${Math.floor(D(pow) / 7)}`);
}
