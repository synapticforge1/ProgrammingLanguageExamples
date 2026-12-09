#! deno run
import { readFileSync } from "node:fs";

const words: string[] = readFileSync("unixdict.txt", "utf-8").split("\n");
const isograms: { [key: number]: string[] } = words.reduce((acc, word) => {
  const charCounts = Array.from(word.toLowerCase()).reduce((countAcc, char) => {
    countAcc[char] = (countAcc[char] || 0) + 1;
    return countAcc;
  }, {} as { [char: string]: number });
  const values = Object.values(charCounts);
  const key = values.length > 0 && new Set(values).size === 1 ? values[0] : null;
  if (key) {
    if (!acc[key]) acc[key] = [];
    acc[key].push(word);
  }
  return acc;
}, {} as { [key: number]: string[] });

delete isograms[null];
Object.keys(isograms).forEach(key => {
  isograms[parseInt(key)] = isograms[parseInt(key)].sort((a, b) => b.length - a.length || a.localeCompare(b));
});

const keys = Object.keys(isograms).map(Number).sort((a, b) => b - a);
keys.forEach(k => {
  if (k > 1) console.log(`(${isograms[k].length}) ${k}-isograms: ${isograms[k]} `);
});

const minChars = 10;
const largeHeterograms = isograms[1]?.filter(word => word.length > minChars) || [];
console.log(`\n(${largeHeterograms.length}) heterograms with more than ${minChars} chars:`);
console.log(largeHeterograms.join("\n"));