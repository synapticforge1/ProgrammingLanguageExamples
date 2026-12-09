// @ts-ignore
import regression from 'npm:regression';

(function main(): void {
    const data: [number, number][] = [
        [0, 1], [1, 6], [2, 17], [3, 34], [4, 57],
        [5, 86], [6, 121], [7, 162], [8, 209], [9, 262], [10, 321]
    ];

    const result = regression.polynomial(data, { order: 2 });
    const [a, b, c] = result.equation;

    // Formatting to match the Rust output
    console.log(`Coefficients (High to Low): [${result.equation}]`);
    console.log(`Equation: ${a.toFixed(1)}x^2 + ${b.toFixed(1)}x + ${c.toFixed(1)}`);
})();