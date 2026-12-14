// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Runs under WASI (wasmtime); the test string is built in, so no data file is read.
function compress(uncompressed: string): Array<i32> {
  // Build the dictionary.
  let dictSize: i32 = 256;
  const dictionary = new Map<string, i32>();
  for (let i = 0; i < dictSize; i++) {
    dictionary.set(String.fromCharCode(i), i);
  }

  let w = "";
  const result = new Array<i32>();
  for (let i = 0; i < uncompressed.length; i++) {
    const c = uncompressed.charAt(i);
    const wc = w + c;
    if (dictionary.has(wc)) {
      w = wc;
    } else {
      result.push(dictionary.get(w));
      // Add wc to the dictionary.
      dictionary.set(wc, dictSize);
      dictSize++;
      w = c;
    }
  }

  // Output the code for w.
  if (w.length > 0) {
    result.push(dictionary.get(w));
  }
  return result;
}

function decompress(compressed: Array<i32>): string {
  // Build the dictionary.
  let dictSize: i32 = 256;
  const dictionary = new Map<i32, string>();
  for (let i = 0; i < dictSize; i++) {
    dictionary.set(i, String.fromCharCode(i));
  }

  let w = String.fromCharCode(compressed[0]);
  let result = w;
  for (let j = 1; j < compressed.length; j++) {
    const k = compressed[j];
    let entry: string;
    if (dictionary.has(k)) {
      entry = dictionary.get(k);
    } else if (k == dictSize) {
      entry = w + w.charAt(0);
    } else {
      throw new Error("Bad compressed k");
    }
    result += entry;

    // Add w+entry[0] to the dictionary.
    dictionary.set(dictSize, w + entry.charAt(0));
    dictSize++;

    w = entry;
  }
  return result;
}

const compressed = compress("TOBEORNOTTOBEORTOBEORNOT");
let line = "[";
for (let i = 0; i < compressed.length; i++) {
  if (i > 0) line += ", ";
  line += compressed[i].toString();
}
line += "]";
console.log(line);
console.log(decompress(compressed));
