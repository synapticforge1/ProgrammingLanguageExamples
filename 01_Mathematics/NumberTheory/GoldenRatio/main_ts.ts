// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): phi and the error are rounded to 14 significant digits (fmt), written like Python's repr (the exponent has two digits), so every language prints the same digits.
// 14 significant digits (D74; the values here are never exact ties), in the form of Python's repr
function fmt(x: number): string {
    const [m, e] = x.toExponential(13).split('e');
    const exp = Number(e);
    if (exp < -4 || exp >= 16) {
        const mm = m.includes('.') ? m.replace(/0+$/, '').replace(/\.$/, '') : m;
        return `${mm}e${exp < 0 ? '-' : '+'}${String(Math.abs(exp)).padStart(2, '0')}`;
    }
    const s = String(Number(x.toPrecision(14)));
    return /[.e]/.test(s) ? s : s + '.0';
}

(function main() {
    let oldPhi: number = 1.0;
    let phi: number = 1.0;
    let iters: number = 0;
    const limit: number = 1e-5;
    while (true) {
        phi = 1.0 + 1.0 / oldPhi;
        iters++;
        if (Math.abs(phi - oldPhi) <= limit) break;
        oldPhi = phi;
    }

    console.log(`Final value of phi : ${fmt(phi)}`);
    const actualPhi: number = (1.0 + Math.sqrt(5.0)) / 2.0;
    console.log(`Number of iterations : ${iters}`);
    console.log(`Error (approx) : ${fmt(phi - actualPhi)}`);
})();
