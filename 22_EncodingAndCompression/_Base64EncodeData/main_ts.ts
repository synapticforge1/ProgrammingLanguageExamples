(async function main() {
  try {
    // 1. Fetch the icon using Deno's native fetch
    const response = await fetch('http://rosettacode.org/favicon.ico');
    
    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    // 2. Get the data as an ArrayBuffer
    const arrayBuffer = await response.arrayBuffer();

    // 3. Convert ArrayBuffer to a Uint8Array
    const uint8Array = new Uint8Array(arrayBuffer);

    // 4. Encode to Base64
    // We can use Deno's standard library or the built-in btoa for small/medium files
    const base64String = btoa(String.fromCharCode(...uint8Array));

    // Print the result
    console.log(base64String);

  } catch (error) {
    console.error('An error occurred:', error);
  }
})();