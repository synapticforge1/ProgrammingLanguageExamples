// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");

const text = fs.readFileSync("rsc/les_mis_135-0.txt", "utf8").toLowerCase();
// Letters, digits and underscore (Unicode-aware, like Python's \w)
const words = text.match(/[\p{L}\p{N}_]+/gu) || [];

const counts = new Map(); // keeps first-seen order
for (const word of words) {
  counts.set(word, (counts.get(word) || 0) + 1);
}

// The sort is stable, so ties keep first-seen order
const sorted = Array.from(counts.entries())
  .sort((a, b) => b[1] - a[1])
  .slice(0, 10);

console.log(`${"WORD".padStart(10)} ${"COUNT".padStart(6)}`);
for (const [word, count] of sorted) {
  console.log(`${word.padStart(10)} ${String(count).padStart(6)}`);
}
