// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): x is printed with six decimals and a two-digit exponent (exp), not with all its digits.
// toExponential writes e+0; the shared output has at least two exponent digits (e+00)
const exp = (x: number): string => x.toExponential(6).replace(/(?<=e[+-])(\d)$/, "0$1");

// Function to calculate f(x)
const f = (x: number): number => x * x * x - 3 * x * x + 2 * x;

// Main function
(function main(): void {
    const step: number = 0.001; // Smaller step values produce more accurate and precise results
    const start: number = -1;
    const stop: number = 3;

    let sign: boolean = f(start) > 0;

    let x: number = start;
    while (x <= stop) {
        const value: number = f(x);

        if (value === 0) {
            // We hit a root
            console.log("Root found at", exp(x));
        } else if ((value > 0) !== sign) {
            // We passed a root
            console.log("Root found near", exp(x));
        }

        // Update our sign
        sign = value > 0;

        x += step;
    }
})();