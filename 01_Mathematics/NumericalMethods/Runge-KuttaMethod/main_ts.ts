// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the lines print like main_py.py's (the standard, D5): no space after "=" and "error:", a plus sign, and e-07 instead of e-7.
function rk4(f: (x: number, y: number) => number, x0: number, y0: number, x1: number, n: number): [number[], number[]] {
    const vx: number[] = new Array(n + 1);
    const vy: number[] = new Array(n + 1);
    const h: number = (x1 - x0) / n;
    vx[0] = x0; let x: number = x0;
    vy[0] = y0; let y: number = y0;
    
    for (let i = 1; i <= n; i++) {
        const k1: number = h * f(x, y);
        const k2: number = h * f(x + 0.5 * h, y + 0.5 * k1);
        const k3: number = h * f(x + 0.5 * h, y + 0.5 * k2);
        const k4: number = h * f(x + h, y + k3);
        vx[i] = x = x0 + i * h;
        vy[i] = y = y + (k1 + k2 + k2 + k3 + k3 + k4) / 6;}
    return [vx, vy];}

function f(x: number, y: number): number {
    return x * Math.sqrt(y);}

// toExponential(4) with a plus sign and two exponent digits, as Python writes it: e-07, not e-7
function exponential(x: number): string {
    return (x < 0 ? "" : "+") + x.toExponential(4).replace(/([+-])(\d)$/, (_, sign, digit) => sign + "0" + digit);}

(function main() {
    const [vx, vy] = rk4(f, 0, 1, 10, 100);

    for (let i = 0; i < vx.length; i += 10) {
        const relativeError: number = vy[i] - (4 + vx[i] * vx[i])**2 / 16;
        console.log(`y(${vx[i].toFixed(1).padStart(4)}) =${vy[i].toFixed(5).padStart(10)} (relative error:${exponential(relativeError).padStart(12)})`);
    }
})();