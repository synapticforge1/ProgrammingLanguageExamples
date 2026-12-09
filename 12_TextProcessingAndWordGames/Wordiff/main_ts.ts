// @ts-ignore
import { dirname, fromFileUrl, join } from "jsr:@std/path";

const SCRIPT_DIR = dirname(fromFileUrl(import.meta.url));
const WORDS_PATH = join(SCRIPT_DIR, "rsc", "words.txt");

const wordRegexp = /^[a-z]{3,}$/;

function loadDictionary(fname: string): Set<string> {
  try {
        // @ts-ignore
    const data = Deno.readTextFileSync(fname);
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

function isWordiff(history: string[], word: string, dic: Set<string>): boolean {
  if (!dic.has(word)) {
    console.log("That word is not in the dictionary.");
    return false;
  }
  if (history.includes(word)) {
    console.log("That word was already used.");
    return false;
  }

  const prev = history[history.length - 1];
  const wChars = [...word];
  const pChars = [...prev];

  if (wChars.length === pChars.length) {
    let diffs = 0;
    for (let i = 0; i < wChars.length; i++) {
      if (wChars[i] !== pChars[i]) diffs++;
    }
    return diffs === 1;
  } else if (wChars.length === pChars.length + 1) {
    return wChars.some((_, i) => {
      const temp = [...wChars];
      temp.splice(i, 1);
      return temp.join("") === prev;
    });
  } else if (wChars.length === pChars.length - 1) {
    return pChars.some((_, i) => {
      const temp = [...pChars];
      temp.splice(i, 1);
      return temp.join("") === word;
    });
  }
  return false;
}

function main() {
  console.log("--- WELCOME TO WORDIFF (DENO) ---");
  console.log("HOW TO PLAY: Change, add, or remove exactly ONE letter.");
  
  const dic = loadDictionary(WORDS_PATH);
  if (dic.size === 0) return;

  const dicArray = [...dic];
  const starts = dicArray.filter((w: string) => w.length === 3 || w.length === 4);
  let current = starts[Math.floor(Math.random() * starts.length)];
  const history = [current];

  console.log(`Starting word: ${current}\n`);

  while (true) {
    const input = prompt(`User (${current}):`);
    if (input === null) break;
    
    const word = input.trim().toLowerCase();
    if (isWordiff(history, word, dic)) {
      history.push(word);
      current = word;
    } else {
      console.log("GAME OVER!");
      break;
    }
  }
}

main();