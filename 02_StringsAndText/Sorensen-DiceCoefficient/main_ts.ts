// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { readFileSync } from "node:fs";

// convert a phrase into a count of bigram tokens of its words
function tokenizetext(txt: string): Map<string, number> {
  const tokens = new Map<string, number>();
  const add = (k: string) => tokens.set(k, (tokens.get(k) ?? 0) + 1);
  for (const wrd of txt.toLowerCase().split(" ")) {
    const chars = Array.from(wrd);
    if (chars.length === 1) add(wrd);
    else for (let i = 0; i < chars.length - 1; i++) add(chars[i] + chars[i + 1]);
  }
  return tokens;
}

// Sorenson-Dice similarity of multisets
function sorensonDice(text1: string, text2: string): number {
  const bc1 = tokenizetext(text1), bc2 = tokenizetext(text2);
  let inter = 0, total = 0;
  for (const [k, n] of bc1) { inter += Math.min(n, bc2.get(k) ?? 0); total += n; }
  for (const n of bc2.values()) total += n;
  return 2 * inter / total;
}

const alltasks = readFileSync("rsc/tasklist_sorenson.txt", "utf8").split("\n");
const lines: string[] = [];
for (const testtext of ["Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"]) {
  const taskvalues: [number, string][] = alltasks.map((t) => [sorensonDice(testtext, t), t]);
  // value descending, ties by task text descending
  taskvalues.sort((a, b) => b[0] - a[0] || (a[1] < b[1] ? 1 : a[1] > b[1] ? -1 : 0));
  lines.push("", `${testtext}:`);
  for (const [val, task] of taskvalues.slice(0, 5)) lines.push(`  ${val.toFixed(6)}  ${task}`);
}
console.log(lines.join("\n"));
