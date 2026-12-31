// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D34): with RC_OFFLINE=1, --offline, or when the fetch fails (note on stderr), it reads the saved rsc/favicon.ico instead.
(async function main() {
  try {
    let uint8Array: Uint8Array | undefined;
    if (!Deno.env.get('RC_OFFLINE') && !Deno.args.includes('--offline')) {
      try {
        // 1. Fetch the icon using Deno's native fetch
        const response = await fetch('http://rosettacode.org/favicon.ico');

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
      uint8Array = await Deno.readFile('rsc/favicon.ico');
    }

    // 4. Encode to Base64
    // We can use Deno's standard library or the built-in btoa for small/medium files
    const base64String = btoa(String.fromCharCode(...uint8Array));

    // Print the result
    console.log(base64String);

  } catch (error) {
    console.error('An error occurred:', error);
  }
})();
