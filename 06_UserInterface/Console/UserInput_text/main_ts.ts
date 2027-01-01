// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: Deno's prompt() returns null at once when stdin is not a terminal (D64), so the two answers are read
// from stdin directly and the prompts ("Enter a Number: ", "Enter a String: ") are written to stdout without
// a newline, as main_py.py prints them.
// Changed (D92): Node's standard library replaces Deno's.
import { readSync } from "node:fs";
import process from "node:process";

const dec = new TextDecoder();
const one = new Uint8Array(1);

function readLine(): string | null {
  const bytes: number[] = [];
  while (true) {
    const n = readSync(0, one); // 0 is stdin
    if (n === 0) {
      return bytes.length ? dec.decode(new Uint8Array(bytes)) : null;
    }
    if (one[0] === 10) return dec.decode(new Uint8Array(bytes)).replace(/\r$/, "");
    bytes.push(one[0]);
  }
}

process.stdout.write("Enter a Number: ");
const numberInput = readLine();
const number = parseInt(numberInput || "0");

process.stdout.write("Enter a String: ");
const string = readLine();

if (isNaN(number)) {
    console.error("Error: Please enter a valid integer.");
} else {
    console.log("\n--- Results ---");
    console.log(`Your input:\n ${number} ${string}`);
}
