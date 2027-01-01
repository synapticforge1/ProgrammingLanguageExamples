// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): Node's standard library replaces Deno's.
// run from the terminal
import { existsSync } from "node:fs";
import { readFile } from "node:fs/promises";
import { join } from "node:path";
import process from "node:process";

const CH2NUM: Record<string, string> = {};
"abc def ghi jkl mno pqrs tuv wxyz".split(' ').forEach((chars, index) => {
    for (const char of chars) {
        CH2NUM[char] = (index + 2).toString();
    }
});

const SHOWN_PATH = "rsc/unixdict.txt";
const LOCAL_PATH = join(process.cwd(), "rsc", "unixdict.txt");

async function getWords(path: string): Promise<string[]> {
    if (!existsSync(path)) {
        console.error(`%cError: Could not find file at ${path}`, "color: red");
        return [];
    }
    const text = await readFile(path, "utf8");
    return text.toLowerCase().split(/\s+/).filter(Boolean);
}

const words = await getWords(LOCAL_PATH);
if (words.length === 0) process.exit(1);

const wordSet = new Set(words);
const num2words: Map<string, string[]> = new Map();
let reject = 0;

for (const word of words) {
    let num = "";
    let isValid = true;
    for (const char of word) {
        if (CH2NUM[char]) {
            num += CH2NUM[char];
        } else {
            isValid = false;
            break;
        }
    }
    if (isValid) {
        const list = num2words.get(num) || [];
        list.push(word);
        num2words.set(num, list);
    } else {
        reject++;
    }
}

// Stats
const moreThanOne = Array.from(num2words.values()).filter(v => v.length > 1).length;
const maxPerNum = Math.max(...Array.from(num2words.values()).map(v => v.length));

console.log(`Read ${words.length} words from '${SHOWN_PATH}'`);
console.log(`\nThere are ${words.length - reject} words in ${SHOWN_PATH} which can be represented by the Textonyms mapping.`);
console.log(`They require ${num2words.size} digit combinations to represent them.`);
console.log(`${moreThanOne} digit combinations represent Textonyms.`);
console.log(`\nThe numbers mapping to the most words map to ${maxPerNum} words each:`);
for (const key of Array.from(num2words.keys()).filter(k => num2words.get(k)!.length === maxPerNum).sort()) {
    console.log(`  ${key} maps to: ${num2words.get(key)!.join(', ')}`);
}

// Interactive Loop (fixed moves instead of prompt(), so the output is deterministic)
const script = ["269", "paw", "home", "12", "9999999999", ""];
for (const move of script) {
    console.log(`\nType a number or a word to get the translation and textonyms: ${move}`);
    const input = move.trim().toLowerCase();
    if (!input) {
        console.log("Thank you");
        break;
    }

    if (/^[2-9]+$/.test(input)) {
        const matches = num2words.get(input);
        console.log(matches
            ? `  Number ${input} has the following textonyms in the dictionary: ${matches.join(', ')}`
            : `  Number ${input} has no textonyms in the dictionary.`);
    } else if (/^[a-z]+$/.test(input)) {
        const num = input.split('').map(c => CH2NUM[c]).join('');
        const inDict = wordSet.has(input) ? "" : "n't";
        const matches = num2words.get(num)?.join(', ') || "";
        console.log(`  Word ${input} is${inDict} in the dictionary and is number ${num} with textonyms: ${matches}`);
    } else {
        console.log(`  I don't understand '${input}'`);
    }
}
