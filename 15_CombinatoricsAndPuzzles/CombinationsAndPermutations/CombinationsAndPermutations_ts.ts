#! bun run --bun
function perm(n: number, k: number): number {
        let result: number = 1.0;
        let i: number = 0.0;
        while (i < k) {
            result *= n - i;
            i += 1.0;
        }
        return result;
}
    
function comb(n: number, k: number): number {
        return perm(n, k) / perm(k, k);
}
    
const P: number = 12.0;
const C: number = 60.0;
let j: number = 1.0;
let k: number = 10.0;
    
while (j < P) {
        console.log(`P(${P},${j}) = ${Math.floor(perm(P, j))}`);
        j += 1.0;
}
    
while (k < C) {
        console.log(`C(${C},${k}) = ${Math.floor(comb(C, k))}`);
        k += 10.0;
}    