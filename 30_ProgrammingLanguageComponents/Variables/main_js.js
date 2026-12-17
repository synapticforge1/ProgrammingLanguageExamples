// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const show = (e1, e2, e3, e4) => console.log(e1 + " " + e2.toFixed(1) + " " + (e3 ? "True" : "False") + " " + e4);

var example1 = 3;          // RC: var a=1;  (function-scoped variable)
let example2 = 3.0;        // RC: let myVar = 'file-scoped variable';
const example3 = true;     // RC: const myConst = 'file-scoped constant';
let example4 = "hello";
show(example1, example2, example3, example4);

example1 = "goodbye";      // the variable now refers to a string
show(example1, example2, example3, example4);
