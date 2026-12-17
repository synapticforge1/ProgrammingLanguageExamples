// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints a missing result as "None" (was "null") so the output matches main_py.

function fib(n: number): number | null {
    function actualFib(n: number): number {
        if (n < 2) {
            return n;
        }
        return actualFib(n - 1) + actualFib(n - 2);
    }

    if (n < 0) {
        return null;
    }
    return actualFib(n);
}

function show(n: number): string {
    const r = fib(n);
    return r === null ? "None" : String(r);
}

for (const n of [-1, 0, 1, 2, 3, 4, 5, 10]) {
    console.log(`Fib(${n}) = ${show(n)}`);
}
