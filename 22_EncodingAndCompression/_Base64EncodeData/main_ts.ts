// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D34): with RC_OFFLINE=1, --offline, or when the fetch fails (note on stderr), it reads the saved rsc/favicon.ico instead.
// Changed (D92): Node's standard library replaces Deno's.
// Changed (D99): the file is fetched over https.
import { readFile } from 'node:fs/promises';
import process from 'node:process';

(async function main() {
  try {
    let uint8Array: Uint8Array | undefined;
    if (!process.env.RC_OFFLINE && !process.argv.slice(2).includes('--offline')) {
      try {
        // 1. Fetch the icon using the built-in fetch
        const response = await fetch('https://rosettacode.org/favicon.ico');

        if (!response.ok) {
          throw new Error(`HTTP error! status: ${response.status}`);
        }

        // 2. Get the data as an ArrayBuffer
        const arrayBuffer = await response.arrayBuffer();

        // 3. Convert ArrayBuffer to a Uint8Array
        uint8Array = new Uint8Array(arrayBuffer);
      } catch (error) {
        console.error(`Fetch failed (${error}); reading rsc/favicon.ico instead`);
      }
    }
    if (uint8Array === undefined) {
      uint8Array = await readFile('rsc/favicon.ico');
    }

    // 4. Encode to Base64
    // The built-in btoa is enough for small/medium files
    const base64String = btoa(String.fromCharCode(...uint8Array));

    // Print the result
    console.log(base64String);

  } catch (error) {
    console.error('An error occurred:', error);
  }
})();
