// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import { join, fromFileUrl, dirname } from "jsr:@std/path";
// @ts-ignore
import { TextLineStream } from "jsr:@std/streams/text-line-stream";

async function main() {
  // Get the directory of the current file (equivalent to os.path.dirname)
  const __dirname = dirname(fromFileUrl(import.meta.url));
  const filePath = join(__dirname, "/rsc/readings.txt");

  let count = 0;
  let invalid = 0;
  let allGood = 0;
  const dateMap = new Map<string, number>();

  try {
    // @ts-ignore
    const file = await Deno.open(filePath);
    
    // Pipe the file stream through a decoder and a line-splitter
    const lineStream = file.readable
      .pipeThrough(new TextDecoderStream())
      .pipeThrough(new TextLineStream());

    for await (const line of lineStream) {
      const trimmed = line.trim();
      if (!trimmed) continue;
      
      count++;
      // Split by one or more whitespace characters
      const fields = trimmed.split(/\s+/);
      const date = fields[0];

      if (fields.length === 49) {
        // Update date frequency map
        dateMap.set(date, (dateMap.get(date) || 0) + 1);

        // Check values at indices 2, 4, ... 48 (24 values)
        let goodCount = 0;
        for (let i = 2; i < fields.length; i += 2) {
          if (parseInt(fields[i], 10) >= 1) {
            goodCount++;
          }
        }

        if (goodCount === 24) {
          allGood++;
        }
      } else {
        invalid++;
      }
    }

    // Output results
    console.log("File = rsc/readings.txt");
    console.log("\nDuplicated dates:");
    for (const [date, v] of dateMap.entries()) {
      if (v > 1) {
        console.log(`  ${date} (${v} times)`);
      }
    }

    const invPercent = (invalid / count) * 100;
    const goodPercent = (allGood / count) * 100;

    console.log(`\nTotal number of records   : ${count}`);
    console.log(`Number of invalid records : ${invalid} (${invPercent.toFixed(2)}%)`);
    console.log(`Number which are all good : ${allGood} (${goodPercent.toFixed(2)}%)`);

  } catch (error) {
    // @ts-ignore
    console.error(`Error reading file: ${error.message}`);
  }
}

// @ts-ignore
if (import.meta.main) {
  main();
}