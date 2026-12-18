// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Import path utilities from JSR (Standard Library)
// @ts-ignore
import * as path from "jsr:@std/path";
// @ts-ignore
import { TextLineStream } from "jsr:@std/streams";

async function main() {
  try {
    // Equivalent to os.path.dirname(os.path.abspath(__file__))
    const currentDir = path.dirname(path.fromFileUrl(import.meta.url));
    const filePath = path.join(currentDir, "/rsc/input.txt");

    // @ts-ignore
    const file = await Deno.open(filePath, { read: true });
    
    // Pipe the file stream through a decoder and a line-splitter
    const lineStream = file.readable
      .pipeThrough(new TextDecoderStream())
      .pipeThrough(new TextLineStream());

    let lineCount = 0;
    let line7 = "";

    for await (const line of lineStream) {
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
    // @ts-ignore
    if (error instanceof Deno.errors.NotFound) {
      console.error("File 'input.txt' not found.");
    } else {
      console.error("An error occurred while reading the file.");
    }
  }
}

// @ts-ignore
if (import.meta.main) {
  main();
}