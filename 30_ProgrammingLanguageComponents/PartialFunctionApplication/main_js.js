// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const fs = (f, s) => s.map(f);
const f1 = x => x * 2;
const f2 = x => x * x;

const fsf1 = fs.bind(null, f1);
const fsf2 = fs.bind(null, f2);

const show = a => "[" + a.join(", ") + "]";
console.log(show(fsf1([1, 2, 3, 4])));
console.log(show(fsf2([1, 2, 3, 4])));
