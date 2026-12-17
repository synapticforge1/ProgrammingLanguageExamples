// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let str: string = "This is a string";

if (/string$/.test(str)) {
  console.log("Ends with string.");
}

str = str.replace(/ a /, " another ");
console.log(str);
