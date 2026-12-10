// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require('fs');

const CH2NUM = {};
'abc def ghi jkl mno pqrs tuv wxyz'.split(' ').forEach((chars, index) => {
    for (const ch of chars) CH2NUM[ch] = String(index + 2);
});

const LOCAL_PATH = 'rsc/unixdict.txt';
const words = fs.readFileSync(LOCAL_PATH, 'utf8').toLowerCase().split(/\s+/).filter(Boolean);
const wordSet = new Set(words);
const num2words = new Map();
let reject = 0;
for (const word of words) {
    let num = '';
    let valid = true;
    for (const ch of word) {
        if (CH2NUM[ch] === undefined) { valid = false; break; }
        num += CH2NUM[ch];
    }
    if (!valid) { reject++; continue; }
    if (!num2words.has(num)) num2words.set(num, []);
    num2words.get(num).push(word);
}
const lists = [...num2words.values()];
const moreThanOne = lists.filter(v => v.length > 1).length;
const maxPerNum = Math.max(...lists.map(v => v.length));

console.log(`Read ${words.length} words from '${LOCAL_PATH}'`);
console.log(`\nThere are ${words.length - reject} words in ${LOCAL_PATH} which can be represented by the Textonyms mapping.`);
console.log(`They require ${num2words.size} digit combinations to represent them.`);
console.log(`${moreThanOne} digit combinations represent Textonyms.`);
console.log(`\nThe numbers mapping to the most words map to ${maxPerNum} words each:`);
for (const key of [...num2words.keys()].filter(k => num2words.get(k).length === maxPerNum).sort()) {
    console.log(`  ${key} maps to: ${num2words.get(key).join(', ')}`);
}

// Interactive conversions: fixed moves instead of stdin, so the output is deterministic
for (const move of ['269', 'paw', 'home', '12', '9999999999', '']) {
    console.log(`\nType a number or a word to get the translation and textonyms: ${move}`);
    const inp = move.trim().toLowerCase();
    if (!inp) {
        console.log('Thank you');
        break;
    }
    if (/^[2-9]+$/.test(inp)) {
        const w = num2words.get(inp);
        console.log(w ? `  Number ${inp} has the following textonyms in the dictionary: ${w.join(', ')}`
                      : `  Number ${inp} has no textonyms in the dictionary.`);
    } else if (/^[a-z]+$/.test(inp)) {
        const num = [...inp].map(c => CH2NUM[c]).join('');
        const w = num2words.get(num) || [];
        console.log(`  Word ${inp} is${wordSet.has(inp) ? '' : "n't"} in the dictionary and is number ${num} with textonyms: ${w.join(', ')}`);
    } else {
        console.log(`  I don't understand '${inp}'`);
    }
}
