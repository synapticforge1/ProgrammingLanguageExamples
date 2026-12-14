// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point<T> {
        x: T;
        y: T;
    
        constructor(x: T, y: T) {
            this.x = x;
            this.y = y;
        }
}
    
(function main() {
        let p = new Point<number>(1.0, 2.5); // p is of type Point<number>
        console.log(`x=${p.x.toFixed(1)}, y=${p.y.toFixed(1)}`);
})();