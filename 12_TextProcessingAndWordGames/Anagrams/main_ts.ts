// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

async function findAnagrams(): Promise<void> {
  try {
    const scriptPath = fileURLToPath(import.meta.url);
    const scriptDir = dirname(scriptPath);
    const filePath = join(scriptDir, "rsc", "unixdict.txt");

    const text = await readFile(filePath, "utf8");
    // filter(word: string) fixes the first linting error
    const words: string[] = text.split(/\r?\n/).filter((word: string) => word.trim().length > 0);

    const anagramMap = new Map<string, string[]>();

    for (const word of words) {
      const sortedKey: string = word.split("").sort().join("");
      
      const list = anagramMap.get(sortedKey) || [];
      list.push(word);
      anagramMap.set(sortedKey, list);
    }

    let maxCount = 0;
    for (const list of anagramMap.values()) {
      if (list.length > maxCount) {
        maxCount = list.length;
      }
    }

    for (const list of anagramMap.values()) {
      if (list.length === maxCount) {
        console.log("[" + list.map((w) => `'${w}'`).join(", ") + "]");
      }
    }
  } catch (error: unknown) {
    // Checking if error is an instance of Error fixes the second linting error
    if (error instanceof Error) {
      console.error("An unexpected error occurred:", error.message);
    } else {
      console.error("An unknown error occurred");
    }
  }
}

findAnagrams();