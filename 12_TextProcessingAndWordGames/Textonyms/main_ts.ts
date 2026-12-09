// run from the terminal
import { join } from "jsr:@std/path@1.1.3";
import { exists } from "jsr:@std/fs@1.0.20";

const CH2NUM: Record<string, string> = {};
"abc def ghi jkl mno pqrs tuv wxyz".split(' ').forEach((chars, index) => {
    for (const char of chars) {
        CH2NUM[char] = (index + 2).toString();
    }
});

const LOCAL_PATH = join(Deno.cwd(), "rsc", "unixdict.txt");

async function getWords(path: string): Promise<string[]> {
    if (!(await exists(path))) {
        console.error(`%cError: Could not find file at ${path}`, "color: red");
        return [];
    }
    const text = await Deno.readTextFile(path);
    return text.toLowerCase().split(/\s+/).filter(Boolean);
}

const words = await getWords(LOCAL_PATH);
if (words.length === 0) Deno.exit(1);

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

console.log(`Read ${words.length} words from ${LOCAL_PATH}`);
console.log(`${moreThanOne} digit combinations represent textonyms.`);

// Interactive Loop
while (true) {
    const input = prompt("\nType a number or word (or press Enter to quit):")?.trim().toLowerCase();
    if (!input) {
        console.log("Thank you");
        break;
    }

    if (/^[2-9]+$/.test(input)) {
        const matches = num2words.get(input);
        console.log(matches ? `  Number ${input} matches: ${matches.join(', ')}` : `  No matches for ${input}.`);
    } else if (/^[a-z]+$/.test(input)) {
        const num = input.split('').map(c => CH2NUM[c]).join('');
        const inDict = wordSet.has(input) ? "" : "n't";
        const matches = num2words.get(num)?.join(', ') || "";
        console.log(`  Word ${input} is${inDict} in the dictionary. Number: ${num}. Textonyms: ${matches}`);
    } else {
        console.log(`  I don't understand "${input}"`);
    }
}