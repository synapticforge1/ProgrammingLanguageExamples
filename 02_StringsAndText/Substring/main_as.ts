// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const s: string = "abcdefgh";
const n: i32 = 2;
const m: i32 = 3;
// starting from n=2 characters in and m=3 in length;
console.log(s.substring(n - 1, n + m - 1));
// starting from n characters in, up to the end of the string;
console.log(s.substring(n - 1));
// whole string minus last character;
console.log(s.substring(0, s.length - 1));
// starting from a known character 'd' within the string and of m length;
let indx: i32 = s.indexOf("d");
console.log(s.substring(indx, indx + m));
// starting from a known substring "cd" within the string and of m length.
indx = s.indexOf("cd");
console.log(s.substring(indx, indx + m));
