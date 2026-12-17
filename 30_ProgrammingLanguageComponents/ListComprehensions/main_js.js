// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's range for z starts at 1 + y and y at 1 + x (strictly increasing); it starts at x and y here so the result matches the other languages (none has a repeated value).
// Triples1 is RC's list-monad version (its bind and range functions); Triples2 is RC's concatMap version; Triples3 filters a product.
const show = (label, ts) =>
    console.log(label + ": [" + ts.map(t => "(" + t.join(", ") + ")").join(", ") + "]");

const n = 20;

// USING A LIST MONAD DIRECTLY, WITHOUT SPECIAL SYNTAX FOR LIST COMPREHENSIONS
const triples1 = (function (n) {

    return mb(r(1,     n), function (x) {  // x <- [1..n]
    return mb(r(x,     n), function (y) {  // y <- [x..n]
    return mb(r(y,     n), function (z) {  // z <- [y..n]
       
       return x * x + y * y === z * z ? [[x, y, z]] : [];
       
    })})});


    // LIBRARY FUNCTIONS
    
    // Monadic bind for lists
    function mb(xs, f) {
        return [].concat.apply([], xs.map(f));
    }

    // Integer range [m..n]
    function r(m, n) {
        return Array.apply(null, Array(n - m + 1))
            .map(function (n, x) {
                return m + x;
            });
    }

})(n);
show("Triples1", triples1);

// concatMap version
const triples2 = (n => {
    'use strict';

    // concatMap :: (a -> [b]) -> [a] -> [b]
    const concatMap = (f, xs) => [].concat.apply([], xs.map(f));

    // enumFromTo :: Int -> Int -> [Int]
    const enumFromTo = (m, n) =>
        Array.from({
            length: Math.floor(n - m) + 1
        }, (_, i) => m + i);

    // [(x, y, z) | x <- [1..n], y <- [x..n], z <- [y..n], x ^ 2 + y ^ 2 == z ^ 2]
    return concatMap(x =>
           concatMap(y =>
           concatMap(z =>

                x * x + y * y === z * z ? [
                    [x, y, z]
                ] : [],

           enumFromTo(y, n)),
           enumFromTo(x, n)),
           enumFromTo(1, n));
})(n);
show("Triples2", triples2);

// generate every ordered candidate, then filter
const all = [];
for (let a = 1; a <= n; a++)
    for (let b = 1; b <= n; b++)
        for (let c = 1; c <= n; c++) all.push([a, b, c]);
show("Triples3", all.filter(([a, b, c]) => a * a + b * b === c * c && a <= b && b <= c));
