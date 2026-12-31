// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function isPrime(n: number): boolean {
    if (n < 2) return false;
    if (n % 2 === 0) return n === 2;
    if (n % 3 === 0) return n === 3;
    let d = 5;
    while (d * d <= n) {
        if (n % d === 0) return false;
        d += 2;
        if (n % d === 0) return false;
        d += 4;
    }
    return true;
}

function compareNumbers(a: number, b: number): number {
    return a - b;
}

function eligibleDivisors(n: number): number[] {
    if (n < 1) {
        return [];
    }
    let divs: number[] = [];
    let k = n % 2 === 0 ? 1 : 2;
    for (let i = k + 1; i * i <= n; i += k) {
        if (n % i === 0) {
            divs.push(i);
            let j = n / i;
            if (j !== i) divs.push(j);
        }
    }
    if (divs.length > 1) divs.sort(compareNumbers);
    return divs;
}

(function main() {
    console.log("Calmo numbers under 1,000:");
    console.log("Number  Eligible divisors           Partial sums");
    console.log("------------------------------------------------");

    const LIMIT = 1000;
    for (let i = 2; i < LIMIT; ++i) {
        let ed = eligibleDivisors(i);
        if (ed.length === 0 || ed.length % 3 !== 0) continue;
        let isCalmo = true;
        let ps: number[] = [];
        for (let j = 0; j < ed.length; j += 3) {
            let sum = ed[j] + ed[j + 1] + ed[j + 2];
            if (!isPrime(sum)) {
                isCalmo = false;
                break;
            }
            ps.push(sum);
        }
        if (isCalmo) {
            let edString = ed.join(", ");
            let psString = ps.join(", ");
            console.log(`${i.toString().padStart(3)}     [${edString}]  \t[${psString}]`);
        }
    }
})();
