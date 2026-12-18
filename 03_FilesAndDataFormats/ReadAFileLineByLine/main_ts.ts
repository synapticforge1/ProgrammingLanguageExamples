// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { join } from "jsr:@std/path";
// @ts-ignore
import { TextLineStream } from "jsr:@std/streams";

// @ts-ignore
if (import.meta.main) {
  // 1. Get the directory of the current script
  // @ts-ignore
  const cwd = import.meta.dirname;
  if (!cwd) throw new Error("Could not determine current directory");

  // 2. Build path to input.txt
  const filePath = join(cwd, "/rsc/input.txt");

  // 3. Open file and read line-by-line
  // @ts-ignore
  const file = await Deno.open(filePath);
  const lineStream = file.readable
    .pipeThrough(new TextDecoderStream())
    .pipeThrough(new TextLineStream());

  for await (const line of lineStream) {
    console.log(line.trim()); // Equivalent to line.strip()
  }
}
