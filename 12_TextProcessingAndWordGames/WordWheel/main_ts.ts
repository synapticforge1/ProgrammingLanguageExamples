// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { join } from "jsr:@std/path";
// @ts-ignore
import { exists } from "jsr:@std/fs";

const GRID = `
N 	D 	E
O 	K 	G
E 	L 	W
`;

async function getWords(): Promise<string[]> {
        // @ts-ignore
  const filePath = join(Deno.cwd(), "rsc", "unixdict.txt");
  
  if (!(await exists(filePath))) {
    console.error(`Error: File not found at ${filePath}`);
    return [];
  }

  // @ts-ignore
  const content = await Deno.readTextFile(filePath);
  return content
    .toLowerCase()
    .split(/\s+/)
    // Added ': string' type annotation here to fix ts(7006)
    .filter((w: string) => w.length > 2 && w.length < 10);
}

/**
 * Creates a character frequency map
 */
function getCounts(text: string): Map<string, number> {
  const counts = new Map<string, number>();
  for (const char of text) {
    counts.set(char, (counts.get(char) || 0) + 1);
  }
  return counts;
}

function solve(gridStr: string, dictionary: string[]): string[] {
  const gridCount = getCounts(gridStr);
  const mid = gridStr[4]; // The 'K' in this specific 3x3 grid

  return dictionary.filter((word) => {
    // Must contain the center letter
    if (!word.includes(mid)) return false;
    
    // Must be constructible from available grid letters
    const wordCount = getCounts(word);
    for (const [char, count] of wordCount) {
      if ((gridCount.get(char) || 0) < count) return false;
    }
    return true;
  });
}

// Execution block
const chars = GRID.trim().toLowerCase().replace(/\s+/g, "");
const dictionary = await getWords();
const found = solve(chars, dictionary);

console.log(`Found ${found.length} words:`);
console.log(found.join("\n"));