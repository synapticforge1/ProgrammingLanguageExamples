// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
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

const WORDS_PATH = "rsc/words.txt";

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
const START_WORD = "boat";
const SCRIPTED_INPUT: string[] = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"];
let scriptPos: i32 = 0;

// Stand-in for prompt(): print the prompt and the next scripted line, as a terminal would show them.
function readLine(promptText: string): string {
  const line = SCRIPTED_INPUT[scriptPos++];
  console.log(promptText + line);
  return line;
}

// Same as /^[a-z]{3,}$/
function validWord(w: string): bool {
  if (w.length < 3) return false;
  for (let i = 0; i < w.length; i++) {
    const c = w.charCodeAt(i);
    if (c < 97 || c > 122) return false;
  }
  return true;
}

function loadDictionary(fname: string): Set<string> {
  const dic = new Set<string>();
  const lines = readTextFile(fname).split("\n");
  for (let i = 0; i < lines.length; i++) {
    const w = lines[i].trim().toLowerCase();
    if (validWord(w)) dic.add(w);
  }
  return dic;
}

function capitalize(n: string): string {
  return n.charAt(0).toUpperCase() + n.slice(1).toLowerCase();
}

function getPlayers(): string[] {
  const names = readLine("Space separated list of contestants (leave empty for single player): ").trim();
  if (names == "") return ["User"];
  const out: string[] = [];
  const parts = names.split(" ");
  for (let i = 0; i < parts.length; i++) {
    if (parts[i].length > 0) out.push(capitalize(parts[i]));
  }
  return out;
}

// s with the character at index i removed
function without(s: string, i: i32): string {
  return s.substring(0, i) + s.substring(i + 1);
}

function isWordiff(history: string[], word: string, dic: Set<string>, comment: bool): bool {
  if (!dic.has(word)) {
    if (comment) console.log("That word is not in my dictionary");
    return false;
  }
  if (history.includes(word)) {
    if (comment) console.log("That word was already used.");
    return false;
  }

  const prev = history[history.length - 1];

  if (word.length < prev.length) {
    let ans = false;
    for (let i = 0; i < prev.length; i++) {
      if (without(prev, i) == word) {
        ans = true;
        break;
      }
    }
    if (!ans && comment) console.log("Word is not derived by removal of one letter.");
    return ans;
  } else if (word.length > prev.length) {
    // the letters of word beyond those of prev must be exactly one
    const diff = new Array<i32>(26).fill(0);
    for (let i = 0; i < word.length; i++) diff[word.charCodeAt(i) - 97]++;
    for (let i = 0; i < prev.length; i++) diff[prev.charCodeAt(i) - 97]--;
    let extra: i32 = 0;
    for (let i = 0; i < 26; i++) {
      if (diff[i] > 0) extra += diff[i];
    }
    if (extra != 1) {
      if (comment) console.log("More than one character insertion difference.");
      return false;
    }
    let ans = false;
    for (let i = 0; i < word.length; i++) {
      if (without(word, i) == prev) {
        ans = true;
        break;
      }
    }
    if (!ans && comment) console.log("Word is not derived by insertion of one letter.");
    return ans;
  }
  let diffs: i32 = 0;
  for (let i = 0; i < word.length; i++) {
    if (word.charCodeAt(i) != prev.charCodeAt(i)) diffs++;
  }
  if (diffs != 1) {
    if (comment) console.log("More or less than exactly one character changed.");
    return false;
  }
  return true;
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
function couldHaveGot(history: string[], dic: Set<string>, limit: i32): string[] {
  const found: string[] = [];
  const all = dic.values();
  for (let i = 0; i < all.length; i++) {
    const w = all[i];
    if (!history.includes(w) && isWordiff(history, w, dic, false)) found.push(w);
  }
  found.sort();
  return found.length > limit ? found.slice(0, limit) : found;
}

function main(): void {
  console.log("--- WELCOME TO WORDIFF ---");
  console.log("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
  console.log("Example: CAT -> COAT -> BOAT -> BOT");
  console.log("-".repeat(26));

  console.log("Initializing dictionary...");
  const dic = loadDictionary(WORDS_PATH);
  if (dic.size == 0) {
    console.log("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
    return;
  }

  // The start word must be three or four letters long
  const start = START_WORD;
  if (!dic.has(start) || (start.length != 3 && start.length != 4)) throw new Error("bad start word");
  const history: string[] = [start];

  const players = getPlayers();
  console.log("\nStarting word: " + start);

  for (let turn = 0; ; turn++) {
    const name = players[turn % players.length];
    const current = history[history.length - 1];
    const word = readLine(name + " (" + current + "): ").trim().toLowerCase();

    if (isWordiff(history, word, dic, true)) {
      history.push(word);
    } else {
      console.log("\nGAME OVER " + name + "!");
      const suggestions = couldHaveGot(history, dic, 10);
      if (suggestions.length > 0) {
        console.log("You could have used: " + suggestions.join(", "));
      }
      break;
    }
  }
}

main();
