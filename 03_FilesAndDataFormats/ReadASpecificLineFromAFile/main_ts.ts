// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import * as path from "node:path";
import { fileURLToPath } from "node:url";
import { open } from "node:fs/promises";

async function main() {
  try {
    // Equivalent to os.path.dirname(os.path.abspath(__file__))
    const currentDir = path.dirname(fileURLToPath(import.meta.url));
    const filePath = path.join(currentDir, "/rsc/input.txt");

    const file = await open(filePath);

    let lineCount = 0;
    let line7 = "";

    for await (const line of file.readLines()) {
      lineCount++;
      if (lineCount === 7) {
        line7 = line.trim();
        break; 
      }
    }

    if (lineCount < 7) {
      console.log(`There are only ${lineCount} lines in the file`);
    } else if (!line7) {
      console.log("The seventh line is empty");
    } else {
      console.log(`The seventh line is : ${line7}`);
    }
  } catch (error) {
    if ((error as NodeJS.ErrnoException).code === "ENOENT") {
      console.error("File 'input.txt' not found.");
    } else {
      console.error("An error occurred while reading the file.");
    }
  }
}

main();