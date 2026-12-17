// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Written for this collection from the task description (not transliterated; Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A "use strict" directive applies to the code it starts: the Function constructor builds sloppy-mode functions.
const sloppy = new Function("return this === undefined");
const strict = new Function('"use strict"; return this === undefined');
console.log("function without directive, this is undefined:", sloppy());
console.log('function with "use strict" directive, this is undefined:', strict());

// @ts-expect-error: the next line has a type error, and the comment says so to the compiler.
const n: number = "text";
console.log("@ts-expect-error covered:", typeof n);

// deno-lint-ignore no-unused-vars
const unused = 1;
console.log("deno-lint-ignore covered an unused variable");
