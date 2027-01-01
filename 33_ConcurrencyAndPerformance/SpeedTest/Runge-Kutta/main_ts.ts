// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.

const END = 10;

type Slope = (t: number, y: number) => number;

const slope: Slope = (t, y) => t * Math.sqrt(y);

// The textbook form: works for any slope function and keeps every point.
function general(f: Slope, steps: number): number {
    const h = END / steps;
    const ys = new Float64Array(steps + 1);
    ys[0] = 1;
    for (let i = 0; i < steps; i++) {
        const t = i * h, y = ys[i];
        const k1 = h * f(t, y);
        const k2 = h * f(t + h / 2, y + k1 / 2);
        const k3 = h * f(t + h / 2, y + k2 / 2);
        const k4 = h * f(t + h, y + k3);
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
    }
    return ys[steps];
}

// The same method with the slope written into the loop, and only the last point kept.
function writtenOut(y: number, steps: number): number {
    const h = END / steps, half = h / 2, sixth = h / 6;
    for (let i = 0; i < steps; i++) {
        const t = i * h, mid = t + half;
        const a = t * Math.sqrt(y);
        const b = mid * Math.sqrt(y + half * a);
        const c = mid * Math.sqrt(y + half * b);
        const d = (t + h) * Math.sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
function extrapolation(f: Slope, steps: number): number {
    const h = END / steps;
    const table = new Float64Array(7);
    let y = 1;
    for (let i = 0; i < steps; i++) {
        const t = i * h, first = f(t, y);
        for (let k = 0; k < table.length; k++) {
            const parts = 2 * (k + 1);
            const part = h / parts;
            let before = y, now = y + part * first;
            for (let s = 1; s < parts; s++) {
                [before, now] = [now, before + 2 * part * f(t + s * part, now)];
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            for (let j = k - 1; j >= 0; j--) {
                const ratio = parts / (2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
function oneByOne(ys: Float64Array, steps: number): void {
    for (let i = 0; i < ys.length; i++) ys[i] = writtenOut(ys[i], steps);
}

// Takes every start value one step further, then does the next step. JavaScript has no vector instructions, but the values do
// not depend on each other, so the processor works on several at once.
function sideBySide(ys: Float64Array, steps: number): void {
    const h = END / steps, half = h / 2, sixth = h / 6;
    for (let step = 0; step < steps; step++) {
        const t = step * h, mid = t + half, end = t + h;
        for (let i = 0; i < ys.length; i++) {
            const y = ys[i];
            const a = t * Math.sqrt(y);
            const b = mid * Math.sqrt(y + half * a);
            const c = mid * Math.sqrt(y + half * b);
            const d = end * Math.sqrt(y + h * c);
            ys[i] = y + sixth * (a + 2 * (b + c) + d);
        }
    }
}

function reportOne(name: string, steps: number, solve: (steps: number) => number): void {
    const start = performance.now();
    const y = solve(steps);
    const ms = performance.now() - start;
    // Neighbouring numbers near 676 are 2^-43 apart, so this is a whole number.
    const units = (y - 676) * 2 ** 43;
    console.log(`One start value, ${name}, ${steps} steps: y(10) = ${y.toFixed(6)}, off by ${units} units in the last place`);
    console.error(`One start value, ${name}, ${steps} steps: ${ms.toFixed(3)} ms`);
}

function reportMany(name: string, steps: number, solve: (ys: Float64Array, steps: number) => void): void {
    const ys = Float64Array.from({ length: 1000 }, (_, i) => 1 + i / 100);
    const start = performance.now();
    solve(ys, steps);
    const ms = performance.now() - start;
    const total = ys.reduce((sum, y) => sum + y, 0);
    console.log(`${ys.length} start values, ${name}, ${steps} steps: sum of y(10) = ${total.toFixed(6)}`);
    console.error(`${ys.length} start values, ${name}, ${steps} steps: ${ms.toFixed(3)} ms`);
}

reportOne("general", 1000000, steps => general(slope, steps));
reportOne("written out", 1000000, steps => writtenOut(1, steps));
reportOne("extrapolation", 10, steps => extrapolation(slope, steps));
reportMany("one by one", 1000, oneByOne);
reportMany("side by side", 1000, sideBySide);
