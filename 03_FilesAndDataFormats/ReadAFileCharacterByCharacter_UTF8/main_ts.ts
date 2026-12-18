// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { join, dirname, fromFileUrl } from "jsr:@std/path";

async function main() {
  // 1. Get current script directory (equivalent to os.path.dirname(os.path.abspath(__file__)))
  const __dirname = dirname(fromFileUrl(import.meta.url));
  const path = join(__dirname, "/rsc/input.txt");

  try {
    // 2. Open the file for reading
    // @ts-ignore
    const file = await Deno.open(path, { read: true });

    // 3. Setup a decoder to handle UTF-8 characters correctly
    const decoder = new TextDecoder("utf-8");
    const buffer = new Uint8Array(4); // 4 bytes is enough for any single UTF-8 char

    // Read loop: Deno's equivalent to reader.read(1)
    // Note: To truly read 1 'character' (not just 1 byte), we use a ReadableStream
    const reader = file.readable
      .pipeThrough(new TextDecoderStream())
      .getReader();

    while (true) {
      const { value, done } = await reader.read();
      if (done) break;

      // In Deno/JS, 'value' from TextDecoderStream can be multiple chars 
      // if the buffer fills, so we iterate through the string's characters.
      for (const char of value) {
        console.log(char);
      }
    }
  } catch (error) {
    // @ts-ignore
    if (error instanceof Deno.errors.NotFound || error instanceof Deno.errors.PermissionDenied) {
      // @ts-ignore
        console.log(`An error occurred: ${error.message}`);
    } else {
      throw error;
    }
  }
}

// @ts-ignore
if (import.meta.main) {
  main();
}