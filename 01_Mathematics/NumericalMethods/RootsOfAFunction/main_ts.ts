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
            console.log("Root found at", x.toExponential());
        } else if ((value > 0) !== sign) {
            // We passed a root
            console.log("Root found near", x.toExponential());
        }

        // Update our sign
        sign = value > 0;

        x += step;
    }
})();