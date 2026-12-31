// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the vectors are printed like main_py.py, as (x, y, z), instead of JSON.stringify's [x,y,z], and the first line has two spaces after each semicolon.
function crossp(a: number[], b: number[]): number[] {
        if (a.length !== 3 || b.length !== 3) {
            throw new Error('For 3D vectors only');
        }
        const [a1, a2, a3] = a;
        const [b1, b2, b3] = b;
        return [a2*b3 - a3*b2, a3*b1 - a1*b3, a1*b2 - a2*b1];
}
    
function dotp(a: number[], b: number[]): number {
        if (a.length !== b.length) {
            throw new Error('Vector sizes must match');
        }
        return a.reduce((sum, aterm, i) => sum + aterm * b[i], 0);
}
    
function scalartriplep(a: number[], b: number[], c: number[]): number {
        return dotp(a, crossp(b, c));
}
    
function vectortriplep(a: number[], b: number[], c: number[]): number[] {
        return crossp(a, crossp(b, c));
}
    
function show(v: number[]): string {
        return `(${v.join(", ")})`;
}

(function main() {
        const a: number[] = [3, 4, 5];
        const b: number[] = [4, 3, 5];
        const c: number[] = [-5, -12, -13];
    
        console.log(`a = ${show(a)};  b = ${show(b)};  c = ${show(c)}`);
        console.log(`a . b = ${dotp(a, b)}`);
        console.log(`a x b = ${show(crossp(a, b))}`);
        console.log(`a . (b x c) = ${scalartriplep(a, b, c)}`);
        console.log(`a x (b x c) = ${show(vectortriplep(a, b, c))}`);
})()   