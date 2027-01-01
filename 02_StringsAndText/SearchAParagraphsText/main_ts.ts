// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the data path uses forward slashes (rsc/Traceback.txt) so it also works in WSL and on Linux.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";
import { join } from "node:path";

// 1. Fix for: Property 'dirname' does not exist on type 'ImportMeta'
// We cast to 'any' or a custom interface to satisfy the compiler
const __dirname = (import.meta as any).dirname;

if (__dirname) {
  try {
    const filePath = join(__dirname, "rsc/Traceback.txt");
    const rawText = await readFile(filePath, "utf8");
    const paragraphs = rawText.split("\n\n");

    for (const p of paragraphs) {
      if (p.includes("SystemError")) {
        const tracebackHeader = "Traceback (most recent call last):";
        const index = p.indexOf(tracebackHeader);

        if (index !== -1) {
          console.log(p.substring(index));
          console.log("----------------");
        }
      }
    }
  } catch (err: unknown) {
    // 2. Fix for: 'err' is of type 'unknown'
    // In modern TypeScript, catch variables are 'unknown' for safety.
    if (err instanceof Error) {
      console.error("Error reading file:", err.message);
    } else {
      console.error("An unknown error occurred");
    }
  }
}