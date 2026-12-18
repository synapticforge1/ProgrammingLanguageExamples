// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { dirname, fromFileUrl, join } from "jsr:@std/path";

async function main() {
  // 1. Get current directory (replaces os.path.dirname(os.path.abspath(__file__)))
  const currentFilePath = fromFileUrl(import.meta.url);
  const cwd = dirname(currentFilePath);

  // 2. Build the path and read the file
  const inputPath = join(cwd, "/rsc/input.txt");
  // @ts-ignore
  const content = await Deno.readTextFile(inputPath);

  console.log(content);
}

// @ts-ignore
if (import.meta.main) {
  main();
}