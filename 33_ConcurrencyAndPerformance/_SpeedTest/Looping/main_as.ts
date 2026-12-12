// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_ts.ts.
// Runs as WASI: no threads, so it is single-threaded (the original is too); standard library only.
function runner(): string {
  const arr = new Array<string>(1000000);
  for (let i = 1; i <= 1000000; i++) {
    arr[i - 1] = i.toString();
  }
  return arr.join(" ") + " ";
}

const start = process.hrtime();
const output = runner();
const end = process.hrtime();

// The string itself is not printed (about 6.9 MB); a summary read back from it is.
let count = 0;
for (let i = 0; i < output.length; i++) {
  if (output.charCodeAt(i) == 32) count++;
}
const last = output.lastIndexOf(" ", output.length - 2) + 1;
console.log("Built a string of " + count.toString() + " numbers: " + output.length.toString() + " characters");
console.log("Last number: " + output.substring(last, output.length - 1));

process.stderr.write(((end - start) / 1000000).toString() + " milli-s\n");
