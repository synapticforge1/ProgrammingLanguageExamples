// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { path_open, fd_read, fd_close, iovec } from "bindings/wasi_snapshot_preview1";

// Read a whole file from the preopened directory (fd 3) through WASI.
function readTextFile(name: string): string {
  const pathBuf = String.UTF8.encode(name);
  const fdPtr = memory.data(4);
  const err = path_open(3, 0, changetype<usize>(pathBuf), pathBuf.byteLength, 0, 2, 0, 0, fdPtr);
  if (err != 0) return "";
  const fd = load<u32>(fdPtr);
  const chunk: i32 = 65536;
  const buf = new ArrayBuffer(chunk);
  const vec = new iovec();
  const nreadPtr = memory.data(4);
  let text = "";
  while (true) {
    vec.buf = changetype<usize>(buf);
    vec.buf_len = chunk;
    if (fd_read(fd, changetype<usize>(vec), 1, nreadPtr) != 0) break;
    const n = load<u32>(nreadPtr);
    if (n == 0) break;
    text += String.UTF8.decodeUnsafe(changetype<usize>(buf), n);
  }
  fd_close(fd);
  return text;
}

// the digit for a letter a-z, or "" for anything else
function digitOf(c: i32): string {
  if (c >= 97 && c <= 99) return "2";
  if (c >= 100 && c <= 102) return "3";
  if (c >= 103 && c <= 105) return "4";
  if (c >= 106 && c <= 108) return "5";
  if (c >= 109 && c <= 111) return "6";
  if (c >= 112 && c <= 115) return "7";
  if (c >= 116 && c <= 118) return "8";
  if (c >= 119 && c <= 122) return "9";
  return "";
}

// the digit string of a word, or "" when it has a letter outside a-z
function toNumber(word: string): string {
  let num = "";
  for (let i = 0; i < word.length; i++) {
    const d = digitOf(word.charCodeAt(i));
    if (d.length == 0) return "";
    num += d;
  }
  return num;
}

function joinWords(list: string[]): string {
  let s = "";
  for (let i = 0; i < list.length; i++) {
    if (i > 0) s += ", ";
    s += list[i];
  }
  return s;
}

function allIn(s: string, lo: i32, hi: i32): bool {
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    if (c < lo || c > hi) return false;
  }
  return true;
}

const SHOWN_PATH = "rsc/unixdict.txt";
const lines: string[] = readTextFile(SHOWN_PATH).toLowerCase().split("\n");
const words: string[] = [];
for (let i = 0; i < lines.length; i++) {
  const w = lines[i].trim();
  if (w.length > 0) words.push(w);
}

const num2words = new Map<string, string[]>();
const wordSet = new Set<string>();
let reject: i32 = 0;
for (let i = 0; i < words.length; i++) {
  const word = words[i];
  const num = toNumber(word);
  if (num.length > 0) {
    if (!num2words.has(num)) num2words.set(num, []);
    num2words.get(num).push(word);
    wordSet.add(word);
  } else {
    reject++;
  }
}

// Stats
const keys: string[] = num2words.keys();
keys.sort((a: string, b: string): i32 => (a < b ? -1 : a > b ? 1 : 0));
let moreThanOne: i32 = 0;
let maxPerNum: i32 = 0;
for (let i = 0; i < keys.length; i++) {
  const n = num2words.get(keys[i]).length;
  if (n > 1) moreThanOne++;
  if (n > maxPerNum) maxPerNum = n;
}

console.log("Read " + words.length.toString() + " words from '" + SHOWN_PATH + "'");
console.log("\nThere are " + (words.length - reject).toString() + " words in " + SHOWN_PATH + " which can be represented by the Textonyms mapping.");
console.log("They require " + keys.length.toString() + " digit combinations to represent them.");
console.log(moreThanOne.toString() + " digit combinations represent Textonyms.");
console.log("\nThe numbers mapping to the most words map to " + maxPerNum.toString() + " words each:");
for (let i = 0; i < keys.length; i++) {
  const list = num2words.get(keys[i]);
  if (list.length == maxPerNum) console.log("  " + keys[i] + " maps to: " + joinWords(list));
}

// Interactive Loop (fixed moves instead of stdin, so the output is deterministic)
const script: string[] = ["269", "paw", "home", "12", "9999999999", ""];
for (let s = 0; s < script.length; s++) {
  const input = script[s];
  console.log("\nType a number or a word to get the translation and textonyms: " + input);
  if (input.length == 0) {
    console.log("Thank you");
    break;
  }
  if (allIn(input, 50, 57)) {
    if (num2words.has(input)) {
      console.log("  Number " + input + " has the following textonyms in the dictionary: " + joinWords(num2words.get(input)));
    } else {
      console.log("  Number " + input + " has no textonyms in the dictionary.");
    }
  } else if (allIn(input, 97, 122)) {
    const num = toNumber(input);
    const inDict = wordSet.has(input) ? "" : "n't";
    const matches = num2words.has(num) ? joinWords(num2words.get(num)) : "";
    console.log("  Word " + input + " is" + inDict + " in the dictionary and is number " + num + " with textonyms: " + matches);
  } else {
    console.log("  I don't understand '" + input + "'");
  }
}
