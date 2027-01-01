// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
import { readFileSync } from "node:fs";

const WORDS_PATH = "rsc/words.txt";

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
const START_WORD = "boat";
const SCRIPTED_INPUT = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"];
let scriptPos = 0;

// Stand-in for prompt(): print the prompt and the next scripted line, as a terminal would show them.
function readLine(promptText: string): string {
  const line = SCRIPTED_INPUT[scriptPos++];
  console.log(promptText + line);
  return line;
}

const wordRegexp = /^[a-z]{3,}$/;

function loadDictionary(fname: string): Set<string> {
  try {
    const data = readFileSync(fname, "utf8");
    return new Set(
      data.split("\n")
        // Added ': string' type annotations to fix linting errors
        .map((w: string) => w.trim().toLowerCase())
        .filter((w: string) => wordRegexp.test(w))
    );
  } catch (_err) {
    console.error(`Could not load dictionary: ${fname}`);
    return new Set();
  }
}

function getPlayers(): string[] {
  const names = readLine("Space separated list of contestants (leave empty for single player): ").trim();
  if (names === "") return ["User"];
  return names.split(/\s+/).map((n: string) => n.charAt(0).toUpperCase() + n.slice(1).toLowerCase());
}

function isWordiff(history: string[], word: string, dic: Set<string>, comment = true): boolean {
  if (!dic.has(word)) {
    if (comment) console.log("That word is not in my dictionary");
    return false;
  }
  if (history.includes(word)) {
    if (comment) console.log("That word was already used.");
    return false;
  }

  const prev = history[history.length - 1];
  const wChars = [...word];
  const pChars = [...prev];

  if (wChars.length < pChars.length) {
    const ans = pChars.some((_, i) => {
      const temp = [...pChars];
      temp.splice(i, 1);
      return temp.join("") === word;
    });
    if (!ans && comment) console.log("Word is not derived by removal of one letter.");
    return ans;
  } else if (wChars.length > pChars.length) {
    // the letters of word beyond those of prev must be exactly one
    const diff = new Array(26).fill(0);
    for (const c of wChars) diff[c.charCodeAt(0) - 97]++;
    for (const c of pChars) diff[c.charCodeAt(0) - 97]--;
    const extra = diff.filter((d: number) => d > 0).reduce((a: number, d: number) => a + d, 0);
    if (extra !== 1) {
      if (comment) console.log("More than one character insertion difference.");
      return false;
    }
    const ans = wChars.some((_, i) => {
      const temp = [...wChars];
      temp.splice(i, 1);
      return temp.join("") === prev;
    });
    if (!ans && comment) console.log("Word is not derived by insertion of one letter.");
    return ans;
  }
  let diffs = 0;
  for (let i = 0; i < wChars.length; i++) {
    if (wChars[i] !== pChars[i]) diffs++;
  }
  if (diffs !== 1) {
    if (comment) console.log("More or less than exactly one character changed.");
    return false;
  }
  return true;
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
function couldHaveGot(history: string[], dic: Set<string>, limit = 10): string[] {
  const found = [...dic].filter((w: string) => !history.includes(w) && isWordiff(history, w, dic, false));
  found.sort();
  return found.slice(0, limit);
}

function main() {
  console.log("--- WELCOME TO WORDIFF ---");
  console.log("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
  console.log("Example: CAT -> COAT -> BOAT -> BOT");
  console.log("-".repeat(26));

  console.log("Initializing dictionary...");
  const dic = loadDictionary(WORDS_PATH);
  if (dic.size === 0) {
    console.log("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
    return;
  }

  // The start word must be three or four letters long
  const start = START_WORD;
  if (!dic.has(start) || (start.length !== 3 && start.length !== 4)) throw new Error("bad start word");
  const history = [start];

  const players = getPlayers();
  console.log(`\nStarting word: ${start}`);

  for (let turn = 0; ; turn++) {
    const name = players[turn % players.length];
    const current = history[history.length - 1];
    const word = readLine(`${name} (${current}): `).trim().toLowerCase();

    if (isWordiff(history, word, dic)) {
      history.push(word);
    } else {
      console.log(`\nGAME OVER ${name}!`);
      const suggestions = couldHaveGot(history, dic);
      if (suggestions.length > 0) {
        console.log("You could have used: " + suggestions.join(", "));
      }
      break;
    }
  }
}

main();
