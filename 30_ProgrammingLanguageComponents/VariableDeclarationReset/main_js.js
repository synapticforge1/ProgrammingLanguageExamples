// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (a Bun script instead of an HTML page). See ATTRIBUTION.md.
"use strict";
let s = [1, 2, 2, 3, 4, 4, 5];
for (let i=0; i<7; i+=1) {
    let curr = s[i], prev;
    if (i>0 && (curr===prev)) {
        console.log(i);
    }
    prev = curr;
}
// 'prev' above is a fresh undefined on every iteration, so nothing is printed.
// Declared once outside the loop it keeps its value and finds the repeats.
let prev;
for (let i=0; i<7; i+=1) {
    let curr = s[i];
    if (i>0 && (curr===prev)) {
        console.log(i);
    }
    prev = curr;
}
