// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A "use strict" directive applies to the code it starts: the Function constructor builds sloppy-mode functions.
const sloppy = new Function("return this === undefined");
const strict = new Function('"use strict"; return this === undefined');
console.log("function without directive, this is undefined:", sloppy());
console.log('function with "use strict" directive, this is undefined:', strict());

// eslint-disable-next-line no-unused-vars
const unused = 1;
console.log("eslint-disable-next-line covered an unused variable");
