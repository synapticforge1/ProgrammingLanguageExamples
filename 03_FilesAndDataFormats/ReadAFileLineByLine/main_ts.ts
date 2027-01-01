// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { join } from "node:path";
import { open } from "node:fs/promises";

// 1. Get the directory of the current script
// @ts-ignore
const cwd = import.meta.dirname;
if (!cwd) throw new Error("Could not determine current directory");

// 2. Build path to input.txt
const filePath = join(cwd, "/rsc/input.txt");

// 3. Open file and read line-by-line
const file = await open(filePath);
for await (const line of file.readLines()) {
  console.log(line.trim()); // Equivalent to line.strip()
}
