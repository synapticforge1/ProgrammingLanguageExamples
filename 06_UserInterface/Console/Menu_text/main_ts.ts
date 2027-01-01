// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: Deno's prompt() returns null at once when stdin is not a terminal, so the menu looped forever on
// piped input (D64); the answer is now read from stdin directly, and the prompt printed to stdout.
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

function menu(lst: string[]): string {
  const n = lst.length;
  
  while (true) {
    console.log("\n   M E N U\n");
    lst.forEach((item, i) => {
      console.log(`${i + 1}: ${item}`);
    });

    process.stdout.write(`\nEnter your choice 1 - ${n} : `);
    const answer = readLine();
    if (answer === null) return "Exit";

    const index = parseInt(answer);
    if (!isNaN(index) && index >= 1 && index <= n) {
      return lst[index - 1];
    }
  }
}

// Top-level code execution
const items = [
  "fee fie",
  "huff and puff",
  "mirror mirror",
  "tick tock",
  "Exit"
];

while (true) {
  const choice = menu(items);

  if (choice === "Exit") {
    console.log("\nGoodbye!");
    break;
  }

  console.log(`\nYou chose : ${choice}`);
}
