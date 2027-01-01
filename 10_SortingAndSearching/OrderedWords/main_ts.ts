// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";

// main.ts

interface OrderedResult {
  maxLength: number;
  words: string[];
}

async function main() {
  const filePath = "./rsc/unixdict.txt";

  try {
    const text = await readFile(filePath, "utf8");
    const words: string[] = text.split(/\s+/);

    const isOrdered = (w: string): boolean => 
      [...w].every((char, i, arr) => i === 0 || arr[i - 1] <= char);

    // Explicitly typing the reducer parameters
    const result = words.reduce((acc: OrderedResult, w: string): OrderedResult => {
      if (!isOrdered(w)) return acc;
      
      const lng = w.length;
      if (lng > acc.maxLength) {
        return { maxLength: lng, words: [w] };
      } else if (lng === acc.maxLength) {
        acc.words.push(w);
      }
      return acc;
    }, { maxLength: 0, words: [] as string[] });

    console.log(result.words.join("\n"));
  } catch (err: unknown) {
    if ((err as NodeJS.ErrnoException).code === "ENOENT") {
      console.error(`Error: The file was not found at ${filePath}`);
    } else if (err instanceof Error) {
      console.error("An error occurred:", err.message);
    }
  }
}

main();