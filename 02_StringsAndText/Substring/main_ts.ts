// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const s = 'abcdefgh';
const [n, m, char, chars] = [2, 3, 'd', 'cd'];
// starting from n=2 characters in and m=3 in length;
console.log(s.slice(n - 1, n + m - 1));   // 'bcd'
// starting from n characters in, up to the end of the string;
console.log(s.slice(n - 1));              // 'bcdefgh'
// whole string minus last character;
console.log(s.slice(0, -1));              // 'abcdefg'
// starting from a known character char="d" within the string and of m length;
let indx = s.indexOf(char);
console.log(s.slice(indx, indx + m));     // 'def'
// starting from a known substring chars="cd" within the string and of m length.
indx = s.indexOf(chars);
console.log(s.slice(indx, indx + m));     // 'cde'
