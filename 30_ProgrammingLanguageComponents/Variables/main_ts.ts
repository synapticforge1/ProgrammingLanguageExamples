// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const show = (e1: number | string, e2: number, e3: boolean, e4: string): void =>
  console.log(e1 + " " + e2.toFixed(1) + " " + (e3 ? "True" : "False") + " " + e4);

let example1: number | string = 3;   // a union type lets the variable change type
let example2: number = 3.0;
const example3: boolean = true;
let example4: string = "hello";
show(example1, example2, example3, example4);

example1 = "goodbye";
show(example1, example2, example3, example4);
