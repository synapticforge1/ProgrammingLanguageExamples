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
    
(function main() {
        for (const u of parens(4)) {
                console.log(u);
        }
})(); 