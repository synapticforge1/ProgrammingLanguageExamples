// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");

// Returns n when every character of the word is used exactly n times, else 0
function isogramLevel(word) {
  const counts = new Map();
  for (const ch of word.toLowerCase()) counts.set(ch, (counts.get(ch) || 0) + 1);
  const values = [...counts.values()];
  if (values.length === 0) return 0;
  return values.every((v) => v === values[0]) ? values[0] : 0;
}

const pyList = (v) => "[" + v.map((w) => `'${w}'`).join(", ") + "]";

const words = fs.readFileSync("rsc/unixdict.txt", "utf-8").split("\n").map((l) => l.trim());

const isograms = {};
for (const word of words) {
  const n = isogramLevel(word);
  if (n > 0) (isograms[n] ||= []).push(word);
}

// Longest first, then alphabetical
for (const k in isograms) {
  isograms[k].sort((a, b) => b.length - a.length || (a < b ? -1 : a > b ? 1 : 0));
}

const keys = Object.keys(isograms).map(Number).sort((a, b) => b - a);
for (const k of keys) {
  if (k > 1) console.log(`(${isograms[k].length}) ${k}-isograms: ${pyList(isograms[k])}`);
}

const minChars = 10;
const large = (isograms[1] || []).filter((w) => w.length > minChars);
console.log(`\n(${large.length}) heterograms with more than ${minChars} chars:`);
console.log(pyList(large));
