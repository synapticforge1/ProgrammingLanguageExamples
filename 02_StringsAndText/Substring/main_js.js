// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var str = "abcdefgh";

var n = 2;
var m = 3;

//  *  starting from n characters in and of m length;
console.log(str.substr(n - 1, m));  // => "bcd"

//  * starting from n characters in, up to the end of the string;
console.log(str.substring(n - 1));  // => "bcdefgh"

//  * whole string minus last character;
console.log(str.substring(0, str.length - 1));  // => "abcdefg"

//  * starting from a known character within the string and of m length;
console.log(str.substr(str.indexOf('d'), m));  // => "def"

//  * starting from a known substring within the string and of m length.
console.log(str.substr(str.indexOf('cd'), m));  // => "cde"
