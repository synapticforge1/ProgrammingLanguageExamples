// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the list is printed as "[a, b, c]" (Python's list format) so the output matches every other language; console.log printed "[ a, b, c ]". Changed (D74): each value is rounded to 14 significant digits, because the last digits depend on the platform's math library.
// compose (<<<) :: (b -> c) -> (a -> b) -> a -> c
function compose<A, B, C>(g: (b: B) => C, f: (a: A) => B): (a: A) => C {
    // Right to left function composition.
    return (x: A) => g(f(x));
}

// GENERIC FUNCTIONS ---------------------------------------

// zipWith :: (a -> b -> c) -> [a] -> [b] -> [c]
function zipWith<A, B, C>(f: (a: A, b: B) => C): (xs: A[]) => (ys: B[]) => C[] {
    // A list constructed by zipping with a
    // custom function, rather than with the
    // default tuple constructor.
    return (xs: A[]) => (ys: B[]) => 
        xs.map((x, i) => f(x, ys[i]));
}

// main :: IO ()
// each value rounded to 14 significant digits (D74), an exact tie going to the even digit
// (toPrecision rounds a tie up, so a tie is found from the exact 40-digit expansion and truncated when the 14th digit is even)
function r14(x: number): number {
    const e = x.toExponential(39);
    const digits = e.slice(0, 1) + e.slice(2, 41);
    if (digits[14] === "5" && /^0*$/.test(digits.slice(15)) && Number(digits[13]) % 2 === 0) {
        return Number(digits[0] + "." + digits.slice(1, 14) + e.slice(41));
    }
    return Number(x.toPrecision(14));
}

(function main(): void {
    // Test
    console.log("[" +
        zipWith(compose)(
            [Math.sin, Math.cos, (x: number) => Math.pow(x, 3)]
        )([Math.asin, Math.acos, (x: number) => Math.pow(x, 1/3)])
        .map(f => String(r14(f(0.5)))).join(", ") + "]"
    );
}).call()
