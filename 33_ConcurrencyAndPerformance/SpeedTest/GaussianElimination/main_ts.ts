// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.

// n rows of n + 1 whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
function equations(n: number): Float64Array[] {
    let seed = 1;
    return Array.from({ length: n }, () => {
        const row = new Float64Array(n + 1);
        for (let j = 0; j < n; j++) {
            seed = seed * 48271 % 2147483647;
            row[j] = seed % 2001 - 1000;
            row[n] += row[j] * (j % 10 + 1);
        }
        return row;
    });
}

// Swaps the row with the largest number in column k with row k. This keeps rounding errors small.
function pivot(rows: Float64Array[], k: number): void {
    let best = k;
    for (let i = k + 1; i < rows.length; i++) {
        if (Math.abs(rows[i][k]) > Math.abs(rows[best][k])) best = i;
    }
    [rows[k], rows[best]] = [rows[best], rows[k]];
}

// Finds the answers from the last one to the first.
function answers(rows: Float64Array[]): Float64Array {
    const n = rows.length;
    const x = new Float64Array(n);
    for (let i = n - 1; i >= 0; i--) {
        const row = rows[i];
        let rest = row[n];
        for (let j = i + 1; j < n; j++) rest -= row[j] * x[j];
        x[i] = rest / row[i];
    }
    return x;
}

// row -= factor * top, for the columns from..to-1
function subtract(row: Float64Array, top: Float64Array, factor: number, from: number, to: number): void {
    for (let j = from; j < to; j++) row[j] -= factor * top[j];
}

// Clears one column at a time.
function rowByRow(rows: Float64Array[]): void {
    const n = rows.length;
    for (let k = 0; k < n; k++) {
        pivot(rows, k);
        const top = rows[k];
        for (let i = k + 1; i < n; i++) subtract(rows[i], top, rows[i][k] / top[k], k + 1, n + 1);
    }
}

// Takes four rows from one, each times its factor, which stands in the columns from `first` on. In Node, two passes of four rows
// were faster than one pass of eight.
function subtractFour(row: Float64Array, rows: Float64Array[], first: number, from: number): void {
    const t0 = rows[first], t1 = rows[first + 1], t2 = rows[first + 2], t3 = rows[first + 3];
    const f0 = row[first], f1 = row[first + 1], f2 = row[first + 2], f3 = row[first + 3];
    for (let j = from; j < row.length; j++) row[j] = row[j] - f0 * t0[j] - f1 * t1[j] - f2 * t2[j] - f3 * t3[j];
}

// Clears eight columns at a time.
function eightColumns(rows: Float64Array[]): void {
    const n = rows.length;
    for (let first = 0; first < n; first += 8) {
        const last = Math.min(first + 8, n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (let k = first; k < last; k++) {
            pivot(rows, k);
            const top = rows[k];
            for (let i = k + 1; i < n; i++) {
                const row = rows[i];
                row[k] /= top[k];
                subtract(row, top, row[k], k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (let i = first + 1; i < last; i++) {
            for (let k = first; k < i; k++) subtract(rows[i], rows[k], rows[i][k], last, n + 1);
        }
        for (let i = last; i < n; i++) {
            subtractFour(rows[i], rows, first, last);
            subtractFour(rows[i], rows, first + 4, last);
        }
    }
}

function report(name: string, n: number, eliminate: (rows: Float64Array[]) => void): void {
    const rows = equations(n);
    const start = performance.now();
    eliminate(rows);
    const x = answers(rows);
    const ms = performance.now() - start;
    const total = x.reduce((sum, answer) => sum + answer, 0);
    const worst = x.reduce((most, answer, i) => Math.max(most, Math.abs(answer - (i % 10 + 1))), 0);
    const verdict = worst < 1e-9 ? "below" : "NOT below";
    console.log(`${name}, ${n} equations: sum of the answers = ${total.toFixed(6)}, largest error ${verdict} 0.000000001`);
    console.error(`${name}, ${n} equations: ${ms.toFixed(3)} ms`);
}

report("Row by row", 500, rowByRow);
report("Fastest form", 500, eightColumns);
