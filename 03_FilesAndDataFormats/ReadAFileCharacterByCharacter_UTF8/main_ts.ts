// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { createReadStream } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

async function main() {
  // 1. Get current script directory (equivalent to os.path.dirname(os.path.abspath(__file__)))
  const __dirname = dirname(fileURLToPath(import.meta.url));
  const path = join(__dirname, "/rsc/input.txt");

  try {
    // 2. Open the file as a stream of text; the "utf8" encoding keeps a character whole when its bytes span two chunks
    const reader = createReadStream(path, "utf8");

    // 3. A chunk holds many characters, so iterate through the string's characters
    for await (const chunk of reader) {
      for (const char of chunk) {
        console.log(char);
      }
    }
  } catch (error) {
    const { code, message } = error as NodeJS.ErrnoException;
    if (code === "ENOENT" || code === "EACCES") {
      console.log(`An error occurred: ${message}`);
    } else {
      throw error;
    }
  }
}

main();