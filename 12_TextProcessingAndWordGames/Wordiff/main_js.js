// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to a fixed script and the local word list. See ATTRIBUTION.md.
const fs = require("fs");

const wordRegexPattern = /^[a-z]{3,}$/;

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
const START_WORD = "boat";
const SCRIPTED_INPUT = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"];
let scriptPos = 0;

// Stand-in for readline's question(): print the prompt and the next scripted line.
function askQuestion(query) {
    const line = SCRIPTED_INPUT[scriptPos++];
    console.log(query + line);
    return line;
}

function loadDictionary(path) {
    const words = fs.readFileSync(path, "utf8").split("\n")
        .map(str => str.trim().toLowerCase())
        .filter(str => wordRegexPattern.test(str));
    return new Set(words);
}

function* cycle(arr) {
    let index = 0;
    while (true) {
        yield arr[index];
        index = (index + 1) % arr.length;
    }
}

function counter(arr) {
    const countMap = {};
    for (const item of arr)
        countMap[item] = (countMap[item] || 0) + 1;
    return countMap;
}

function subtractCounters(c0, c1) {
    const result = {...c0};

    for (const [key, count] of Object.entries(c1))
        if (result[key]) {
            result[key] -= count;
            if (result[key] <= 0) {
                delete result[key];
            }
        }

    return result;
}

function getPlayers() {
    const names = askQuestion("Space separated list of contestants (leave empty for single player): ").trim();
    if (names === "")
        return ["User"];
    return names.split(/\s+/).map(n => n.charAt(0).toUpperCase() + n.slice(1).toLowerCase());
}

function isWordiff(wordiffs, word, dict, comment = true) {
    const current = wordiffs[wordiffs.length-1];

    if (!dict.has(word)) {
        if (comment) console.log("That word is not in my dictionary");
        return false;
    }
    if (wordiffs.includes(word)) {
        if (comment) console.log("That word was already used.");
        return false;
    }

    if (word.length < current.length)
        return isWordiffRemoval(word, current, comment);
    else if (word.length > current.length)
        return isWordiffInsertion(word, current, comment);
    return isWordiffChange(word, current, comment);
}

function isWordiffRemoval(word, previous, comment) {
    const possible = new Set();
    for (let i = 0; i < previous.length; i++)
        possible.add(previous.slice(0, i)+previous.slice(i+1));
    const ans = possible.has(word);
    if (!ans && comment) console.log("Word is not derived by removal of one letter.");
    return ans;
}

function isWordiffInsertion(word, previous, comment) {
    const diff = subtractCounters(counter(word), counter(previous));
    const diffCount = Object.values(diff).reduce((a, v) => a + v, 0);
    if (diffCount !== 1) {
        if (comment) console.log("More than one character insertion difference.");
        return false;
    }

    const insert = Object.keys(diff)[0];
    const possible = new Set();
    for (let i = 0; i < previous.length + 1; i++)
        possible.add(previous.slice(0, i)+insert+previous.slice(i));
    const ans = possible.has(word);
    if (!ans && comment) console.log("Word is not derived by insertion of one letter.");
    return ans;
}

function isWordiffChange(word, previous, comment) {
    let diffCount = 0;
    for (let i = 0; i < word.length; i++)
        if (word[i] !== previous[i]) diffCount++;
    if (diffCount !== 1) {
        if (comment) console.log("More or less than exactly one character changed.");
        return false;
    }
    return true;
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
function couldHaveEntered(wordiffs, dict, limit = 10) {
    const found = [...dict].filter(word => !wordiffs.includes(word) && isWordiff(wordiffs, word, dict, false));
    found.sort();
    return found.slice(0, limit);
}

function main() {
    console.log("--- WELCOME TO WORDIFF ---");
    console.log("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
    console.log("Example: CAT -> COAT -> BOAT -> BOT");
    console.log("-".repeat(26));

    console.log("Initializing dictionary...");
    const dictionary = loadDictionary("rsc/words.txt");
    if (dictionary.size === 0) {
        console.log("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
        return;
    }

    // The start word must be three or four letters long
    if (!dictionary.has(START_WORD) || (START_WORD.length !== 3 && START_WORD.length !== 4))
        throw new Error("bad start word");
    const wordiffs = [START_WORD];

    const players = getPlayers();
    console.log(`\nStarting word: ${START_WORD}`);

    const playersCycle = cycle(players);
    while (true) {
        const currentPlayer = playersCycle.next().value;
        const word = askQuestion(`${currentPlayer} (${wordiffs[wordiffs.length-1]}): `).trim().toLowerCase();

        if (isWordiff(wordiffs, word, dictionary)) {
            wordiffs.push(word);
        } else {
            console.log(`\nGAME OVER ${currentPlayer}!`);
            const alternatives = couldHaveEntered(wordiffs, dictionary);
            if (alternatives.length > 0)
                console.log("You could have used: " + alternatives.join(", "));
            break;
        }
    }
}

main();
