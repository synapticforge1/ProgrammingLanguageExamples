// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const swapcase = (s) => [...s].map(c => c === c.toUpperCase() ? c.toLowerCase() : c.toUpperCase()).join("");
const capitalize = (s) => s.charAt(0).toUpperCase() + s.slice(1).toLowerCase();
// like Python's str.title(): a letter after a non-letter starts a word
const title = (s) => s.replace(/[A-Za-z]+/g, capitalize);
// like Python's string.capwords(): capitalize each space-separated word
const capwords = (s) => s.split(" ").map(capitalize).join(" ");

var string = "alphaBETA";
console.log(string.toUpperCase());
console.log(string.toLowerCase());
console.log(swapcase(string));
console.log(capitalize("fOo bAR"));
console.log(title("fOo bAR"));
console.log(capwords("fOo bAR"));
console.log(title("foo's bar"));
console.log(capwords("foo's bar"));
