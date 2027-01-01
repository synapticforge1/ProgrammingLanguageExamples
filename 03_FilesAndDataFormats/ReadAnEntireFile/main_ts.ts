// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

async function main() {
  // 1. Get current directory (replaces os.path.dirname(os.path.abspath(__file__)))
  const currentFilePath = fileURLToPath(import.meta.url);
  const cwd = dirname(currentFilePath);

  // 2. Build the path and read the file
  const inputPath = join(cwd, "/rsc/input.txt");
  const content = await readFile(inputPath, "utf8");

  console.log(content);
}

main();