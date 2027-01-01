// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D36): rewritten as a fixed, non-interactive demo on the task's example pad; the menu version is in git history.
// Changed (D92): Node's standard library replaces Deno's.
import { copyFileSync, readFileSync, rmSync, writeFileSync } from "node:fs";

const PAD = "rsc/pad.1tp"; // the task's Wikipedia example pad (never changed)
const COPY = "otp_demo.1tp"; // temporary working copy, deleted at the end
const MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
const letters = (s: string): string => s.toUpperCase().replace(/[^A-Z]/g, "");

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
function shift(text: string, key: string, sign: number): string {
  let out = "";
  for (let i = 0; i < text.length; i++) {
    const v = (text.charCodeAt(i) - 65 + sign * (key.charCodeAt(i) - 65) + 26) % 26;
    out += String.fromCharCode(v + 65);
  }
  return out;
}

function readLines(path: string): string[] {
  const lines = readFileSync(path, "utf8").split("\n");
  lines.pop(); // text after the final newline
  return lines;
}

function writeLines(path: string, lines: string[]): void {
  writeFileSync(path, lines.join("\n") + "\n");
}

// Use the next unused pad line: return its index and mark it used with '-'.
function useKey(lines: string[]): number {
  for (let i = 0; i < lines.length; i++) {
    if (lines[i].startsWith(" ")) {
      lines[i] = "-" + lines[i].slice(1);
      return i;
    }
  }
  throw new Error("pad is all used up");
}

copyFileSync(PAD, COPY);
let lines = readLines(COPY);
const used = lines.filter((l) => l.startsWith("-")).length;
console.log(`Pad copy ${COPY}: ${lines.length} lines, ${used} used`);

const plain = letters(MESSAGE);
console.log(`Message    : ${MESSAGE}`);
console.log(`Plaintext  : ${plain}`);

const idx = useKey(lines);
let key = letters(lines[idx]).slice(0, plain.length);
console.log(`Pad line   : ${idx + 1}`);
console.log(`Key letters: ${key}`);
const cipher = shift(plain, key, 1);
console.log(`Ciphertext : ${cipher}`);
writeLines(COPY, lines);

console.log("Pad copy after encryption:");
for (const line of readLines(COPY)) console.log(line.trimEnd());

// The receiver's side: the same pad line, now marked used, decrypts the message.
lines = readLines(COPY);
key = letters(lines[idx]).slice(0, cipher.length);
console.log(`Decrypted  : ${shift(cipher, key, -1)}`);

rmSync(COPY);
console.log("Pad copy deleted.");
