// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the triples print as Python tuples, (3, 4, 5), instead of JSON arrays, to match main_py.py.
const n: number = 13;

function method1(N: number = n): [number[][], number[][], number[][]] {
    const squares: number[] = Array.from({ length: N + 1 }, (_, x) => x ** 2);
    const sqrset: Set<number> = new Set(squares);
    const tri90: Set<string> = new Set();
    const tri60: Set<string> = new Set();
    const tri120: Set<string> = new Set();

    for (let a = 1; a <= N; a++) {
        const a2 = squares[a];
        for (let b = 1; b <= a; b++) {
            const b2 = squares[b];
            let c2 = a2 + b2;
            if (sqrset.has(c2)) {
                tri90.add(JSON.stringify([a, b, Math.sqrt(c2)].sort((x, y) => x - y)));
            }
            const ab = a * b;
            c2 -= ab;
            if (sqrset.has(c2)) {
                tri60.add(JSON.stringify([a, b, Math.sqrt(c2)].sort((x, y) => x - y)));
            }
            c2 += 2 * ab;
            if (sqrset.has(c2)) {
                tri120.add(JSON.stringify([a, b, Math.sqrt(c2)].sort((x, y) => x - y)));
            }
        }
    }

    // Define sortFn inside the function so the return statement can see it
    const sortFn = (a: any, b: any) => a[0] - b[0];

    // deno-fmt-ignore
    return [
        Array.from(tri90).map(s => JSON.parse(s)).sort(sortFn),
        Array.from(tri60).map(s => JSON.parse(s)).sort(sortFn),
        Array.from(tri120).map(s => JSON.parse(s)).sort(sortFn)
    ];
}

(function main() {
    console.log(`Integer triangular triples for sides 1..${n}:`);
    const angles = [90, 60, 120];
    const results = method1(n);
    for (let i = 0; i < 3; i++) {
        console.log(`  ${angles[i].toString().padStart(3)} degrees has ${results[i].length} solutions:\n    [${results[i].map(([a, b, c]: number[]) => `(${a}, ${b}, ${c})`).join(", ")}]`);
    }

    const [, t60] = method1(10000);
    const notsame = t60.filter(([a, b, c]) => a !== b || b !== c).length;
    console.log('Extra credit:', notsame);
})();