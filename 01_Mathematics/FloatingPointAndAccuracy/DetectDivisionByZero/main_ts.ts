// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the task says to detect the error without checking the denominator, so the `y === 0` test is replaced by a test of the quotient (infinite or NaN); an integer quotient prints with ".0" so 0 shows as 0.0, as in main_py.py.
function divCheck(x: number, y: number): string {
        const q = x / y;
        if (!Number.isFinite(q)) {
                return "Attempt to divide by zero";
        } else {
                return Number.isInteger(q) ? q.toFixed(1) : String(q);
        }
}

(function main() {
        console.log(divCheck(0, 40));
        console.log(divCheck(40, 0));
})();
