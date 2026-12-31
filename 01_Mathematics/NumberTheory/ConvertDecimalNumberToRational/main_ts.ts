// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the tolerance is 0 (was 1.0E-6), so the loop stops only at the exact fraction (4527027/5000000, 259259/500000, 3/4, the task's acceptable output) and not at an approximation such as 37031/71417; Rosetta Code behaviour is the standard.
function toFraction(x: number): string {
    if (x < 0) {
        return "-" + toFraction(-x);
    }
    const tolerance = 0;
    let h1 = 1.0;
    let h2 = 0.0;
    let k1 = 0.0;
    let k2 = 1.0;
    let b = x;
    do {
        const a = Math.floor(b);
        let aux = h1;
        h1 = a * h1 + h2;
        h2 = aux;
        aux = k1;
        k1 = a * k1 + k2;
        k2 = aux;
        b = 1 / (b - a);
    } while (Math.abs(x - h1 / k1) > x * tolerance);

    return `${Math.round(h1)}/${Math.round(k1)}`;
}

(function main() {
    const floats = [0.9054054, 0.518518, 0.75];
    for (const d of floats) {
        const fraction = toFraction(d);
        console.log(`${d} ${fraction}`);
    }

    const strings = "0.9054054 0.518518 0.75".split(" ");
    for (const s of strings) {
        const fraction = toFraction(parseFloat(s));
        console.log(`${s} ${fraction}`);
    }
})();