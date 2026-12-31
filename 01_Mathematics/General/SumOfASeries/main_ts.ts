// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function Invsqr(n: number): number {
        return 1 / (n * n);
}
    
(function main(): void {
        const start: number = 1;
        const end: number = 1000;
        let sum: number = 0.0;
    
        for (let i: number = start; i <= end; i++) {
            sum += Invsqr(i);
        }
    
        console.log(sum.toFixed(14));
})()
