// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";

const lesMisFile = "rsc/les_mis_135-0.txt";

async function countWords(fname: string): Promise<Map<string, number>> {
  const text = await readFile(fname, "utf8");
  // Match all word sequences: letters, digits and underscore (Unicode-aware, like Python's \w)
  const words = text.toLowerCase().match(/[\p{L}\p{N}_]+/gu) || [];
  
  const counts = new Map<string, number>();
  for (const word of words) {
    counts.set(word, (counts.get(word) || 0) + 1);
  }
  return counts;
}

async function mostCommonWordsInFile(fname: string, n: number) {
  const countsMap = await countWords(fname);
  
  // Convert Map to Array and sort by count (descending); the sort is stable, so ties keep first-seen order
  const sorted = Array.from(countsMap.entries())
    .sort((a, b) => b[1] - a[1])
    .slice(0, n);

  console.log(`${"WORD".padStart(10)} ${"COUNT".padStart(6)}`);
  for (const [word, count] of sorted) {
    console.log(`${word.padStart(10)} ${count.toString().padStart(6)}`);
  }
}

const n = 10;
mostCommonWordsInFile(lesMisFile, n);
