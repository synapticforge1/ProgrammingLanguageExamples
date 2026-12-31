// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): random numbers come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs, instead of Math.random.
// Changed (D29): a coordinate is the integer u = 2 * state - 2147483647 (x = u / 2147483647, between -1 and 1) and the test is u * u + v * v < 2147483647^2 instead of hypot(x, y) < 1, so no rounding decides a throw.
// Changed: the last run has 10,000,000 throws instead of 100,000,000, so that slower languages finish too; every estimate prints with 7 decimals, which is exact for these counts.
const M = 2147483647;
const M2 = BigInt(M) * BigInt(M);
let state = 1;

function coordinate(): number {
        state = state * 48271 % M; // below 2^53, so exact
        return 2 * state - M;
}

// BigInt: the squares need up to 63 bits, more than a number holds exactly.
function isInside(x: number, y: number): boolean {
        const u = BigInt(x), v = BigInt(y);
        return u * u + v * v < M2;
}
    
(function main(): void {
        let throws = 1000;
        console.log((4.0 * Array.from({ length: throws }, () => 
            isInside(coordinate(), coordinate()) ? 1 : 0
        ).reduce((a: number, b: number) => a + b, 0) / throws).toFixed(7));

        throws = 1000000;
        console.log((4.0 * Array.from({ length: throws }, () => 
            isInside(coordinate(), coordinate()) ? 1 : 0
        ).reduce((a: number, b: number) => a + b, 0) / throws).toFixed(7));

        throws = 10000000;
        console.log((4.0 * Array.from({ length: throws }, () => 
            isInside(coordinate(), coordinate()) ? 1 : 0
        ).reduce((a: number, b: number) => a + b, 0) / throws).toFixed(7));
})();
