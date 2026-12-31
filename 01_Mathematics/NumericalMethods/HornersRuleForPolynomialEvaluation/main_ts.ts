// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function horner(coeffs: number[], x: number): number {
        let acc = 0;
        for (let i = coeffs.length - 1; i >= 0; i--) {
            acc = acc * x + coeffs[i];
        }
        return acc;
}
    
(function main() {
        console.log(horner([-19, 7, -4, 6], 3));
})();
    
    