// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): the last column was approx - f in the %.2e form; it now checks |approx - f| < 1e-12, because the digits of the difference (up to 4.7e-13) depend on the rounding of the math library.
function test_func(x: number): number { return Math.cos(x); }

function mapper(x: number, min_x: number, max_x: number, min_to: number, max_to: number): number {
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to;
}

function cheb_coef(func: (x: number) => number, n: number, min: number, max: number): number[] {
    let coef: number[] = new Array(n).fill(0.0);
    for (let i = 0; i < n; i++) {
        const node = Math.cos(Math.PI * (i + 0.5) / n);
        const f = func(mapper(node, -1, 1, min, max)) * 2 / n;
        for (let j = 0; j < n; j++) {
            coef[j] += f * Math.cos(Math.PI * j * (i + 0.5) / n);
        }
    }
    return coef;
}

function cheb_approx(x: number, n: number, min: number, max: number, coef: number[]): number {
    const x_mapped = mapper(x, min, max, -1, 1);
    if (n === 0) return 0;
    if (n === 1) return coef[0] / 2;

    let p0 = 1.0;
    let p1 = x_mapped;
    let res = (coef[0] / 2) + (coef[1] * p1);
    
    const two_x = 2 * x_mapped;
    for (let i = 2; i < n; i++) {
        let p2 = two_x * p1 - p0;
        res += coef[i] * p2;
        p0 = p1;
        p1 = p2;
    }
    return res;
}

(function main() {
    const [N, min, max] = [10, 0, 1];
    const c = cheb_coef(test_func, N, min, max);
    
    console.log("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12");
    for (let i = 0; i <= 20; i++) {
        let x = mapper(i, 0.0, 20.0, min, max);
        let f = test_func(x);
        let approx = cheb_approx(x, N, min, max, c);
        console.log(`\t${x.toFixed(3)} \t${f.toFixed(10)} \t${approx.toFixed(10)} \t${Math.abs(approx - f) < 1e-12 ? "yes" : "no"}`);
    }
})();
