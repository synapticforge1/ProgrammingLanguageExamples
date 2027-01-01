// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
function dotp(a: number[], b: number[]): number {
        if (a.length !== b.length) {
                throw new Error('Vector sizes must match');
        }
        return a.reduce((sum, aterm, index) => sum + aterm * b[index], 0);
}
const a = [1, 3, -5];
const b = [4, -2, -1];
console.log(dotp(a, b));