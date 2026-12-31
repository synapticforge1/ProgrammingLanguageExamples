// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): added the dynamic programme (as the Rosetta Code C solution) and its printing for the task's three lists, so the program solves the task and matches main_py.py.
// Define a recursive type for the nested structure
type NestedNumber = number | NestedNumber[];

function* parens(n: number): Generator<NestedNumber> {
    // Update aux to use the recursive type
    function* aux(n: number, k: number): Generator<NestedNumber> {
        if (n === 1) {
            yield k;
        } else if (n === 2) {
            yield [k, k + 1];
        } else {
            for (let i = 1; i < n; i++) {
                // TypeScript now knows u and v are NestedNumbers
                for (const u of aux(i, k)) {
                    for (const v of aux(n - i, k + i)) {
                        yield [u, v]; // This is now valid
                    }
                }
            }
        }
    }
    yield* aux(n, 0);
}

function show(t: NestedNumber): string {
    return typeof t === "number" ? String(t) : "[" + show(t[0]) + ", " + show(t[1]) + "]";
}

function chainOrder(dims: number[]): [number, number[][]] {
    const n = dims.length - 1;
    const m: number[][] = Array.from({ length: n }, () => new Array(n).fill(0));
    const s: number[][] = Array.from({ length: n }, () => new Array(n).fill(0));
    for (let len = 1; len < n; len++) {
        for (let i = 0; i < n - len; i++) {
            const j = i + len;
            m[i][j] = 2147483647;
            for (let k = i; k < j; k++) {
                const cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1];
                if (cost < m[i][j]) {
                    m[i][j] = cost;
                    s[i][j] = k;
                }
            }
        }
    }
    return [m[0][n - 1], s];
}

function order(s: number[][], i: number, j: number): string {
    if (i === j) return String.fromCharCode(i + 65);
    return "(" + order(s, i, s[i][j]) + order(s, s[i][j] + 1, j) + ")";
}

(function main() {
    for (const u of parens(4)) {
        console.log(show(u));
    }
    console.log();
    const lists = [
        [5, 6, 3, 1],
        [1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
        [1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10],
    ];
    for (const dims of lists) {
        const [cost, s] = chainOrder(dims);
        console.log("Dims  : [" + dims.join(", ") + "]");
        console.log("Order : " + order(s, 0, dims.length - 2));
        console.log("Cost  : " + cost);
        console.log();
    }
})();
