// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the coefficient list is printed with one decimal and ", " between the items, like main_py.py ("[3.0, 2.0, 1.0]" instead of "[3,2,1]").
// @ts-ignore
import regression from 'npm:regression@2.0.1';

(function main(): void {
    const data: [number, number][] = [
        [0, 1], [1, 6], [2, 17], [3, 34], [4, 57],
        [5, 86], [6, 121], [7, 162], [8, 209], [9, 262], [10, 321]
    ];

    const result = regression.polynomial(data, { order: 2 });
    const [a, b, c] = result.equation;

    // Formatting to match the Rust output
    console.log(`Coefficients (High to Low): [${result.equation.map((v: number) => v.toFixed(1)).join(', ')}]`);
    console.log(`Equation: ${a.toFixed(1)}x^2 + ${b.toFixed(1)}x + ${c.toFixed(1)}`);
})();