// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): x and y print with 10 decimals instead of all digits, because the last digits depend on how the compiler orders the arithmetic and, with the tolerance 1e-8, are not those of the true point.
// @ts-ignore   
import process from 'node:process';

function deCasteljau(c0: number, c1: number, c2: number, t: number): number {
    const s = 1.0 - t;
    return s * (s * c0 + t * c1) + t * (s * c1 + t * c2);
}

const xConvexLeftParabola = (t: number): number => deCasteljau(2, -8, 2, t);
const yConvexRightParabola = (t: number): number => deCasteljau(1, 2, 3, t);
const implicitEquation = (x: number, y: number): number => 5 * Math.pow(x, 2) + y - 5;

function f(t: number): number {
    if (t === null || isNaN(t)) return NaN;
    return implicitEquation(xConvexLeftParabola(t), yConvexRightParabola(t)) + t;
}

function aitken(func: (n: number) => number, p0: number): number {
    const p1 = func(p0);
    const p2 = func(p1);
    return p0 - Math.pow(p1 - p0, 2) / (p2 - 2 * p1 + p0);
}

function steffensenAitken(func: (n: number) => number, pinit: number, tol: number, maxiter: number): number {
    let p0 = pinit;
    let p = aitken(func, p0);
    let iter = 1;
    
    while (Math.abs(p - p0) > tol && iter < maxiter) {
        p0 = p;
        p = aitken(func, p0);
        iter++;
    }
    
    return Math.abs(p - p0) > tol ? NaN : p;
}

function testSteffensen(tol: number = 0.00000001, iters: number = 1000, stepsize: number = 0.1): void {
    for (let t0 = 0; t0 <= 1.01; t0 += stepsize) {
        process.stdout.write(`t0 = ${t0.toFixed(1)} : `);
        const t = steffensenAitken(f, t0, tol, iters);
        
        if (isNaN(t)) {
            console.log('no answer');
        } else {
            const x = xConvexLeftParabola(t);
            const y = yConvexRightParabola(t);
            if (Math.abs(implicitEquation(x, y)) <= tol) {
                console.log(`intersection at (${x.toFixed(10)}, ${y.toFixed(10)})`);
            } else {
                console.log('spurious solution');
            }
        }
    }
}

(function main(): void {
    testSteffensen();
})();