// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function perm(n, k) {
    let result = 1;
    let i = 0;
    while (i < k) {
        result *= n - i;
        i += 1;
    }
    return result;
}

function comb(n, k) {
    return perm(n, k) / perm(k, k);
}

// toFixed(1) and BigInt print the floats like the shared output (exact digits, "12.0").
const P = 12;
const C = 60;
let j = 1;
let k = 10;
while (j < P) {
    console.log(`P(${P.toFixed(1)},${j.toFixed(1)}) = ${BigInt(Math.floor(perm(P, j)))}`);
    j += 1;
}
while (k < C) {
    console.log(`C(${C.toFixed(1)},${k.toFixed(1)}) = ${BigInt(Math.floor(comb(C, k)))}`);
    k += 10;
}
