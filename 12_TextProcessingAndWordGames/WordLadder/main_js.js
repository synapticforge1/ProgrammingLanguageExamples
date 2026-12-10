// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated to read rsc/unixdict.txt and print the shared format. See ATTRIBUTION.md.
const fs = require("fs");

// Returns true if strings s1 and s2 differ by one character.
function oneAway(s1, s2) {
    if (s1.length !== s2.length) return false;
    let diff = 0;
    for (let i = 0; i < s1.length; i++) {
        if (s1[i] !== s2[i]) {
            if (diff) return false;
            diff++;
        }
    }
    return diff === 1;
}

// Join a sequence of strings into a single string using the given separator.
function join(arr, separator) {
    return arr.join(separator);
}

// If possible, print the shortest chain of single-character modifications that
// leads from "from" to "to", with each intermediate step being a valid word.
// This is an application of breadth-first search; neighbours are taken in word-list order.
function wordLadder(words, from, to) {
    const found = words.get(from.length);
    const poss = found && found.slice(); // a copy: the search removes the words it has reached
    if (poss) {
        const queue = [[from]];
        for (let head = 0; head < queue.length; head++) {
            const curr = queue[head];
            for (let i = 0; i < poss.length; i++) {
                const word = poss[i];
                if (!oneAway(word, curr[curr.length - 1])) continue;
                if (word === to) {
                    console.log(join(curr.concat(to), " -> "));
                    return true;
                }
                queue.push(curr.concat(word));
                poss.splice(i, 1);
                i--;
            }
        }
    }
    console.log(`${from} can not be turned into ${to}`);
    return false;
}

// Main logic
function main() {
    const words = new Map();
    const dictionary = fs.readFileSync("rsc/unixdict.txt", "utf8")
        .split("\n")
        .map((w) => w.trim().toLowerCase())
        .filter((w) => w.length > 0);
    for (const word of dictionary) {
        if (!words.has(word.length)) words.set(word.length, []);
        words.get(word.length).push(word);
    }

    wordLadder(words, "boy", "man");
    wordLadder(words, "girl", "lady");
    wordLadder(words, "john", "jane");
    wordLadder(words, "alien", "drool");
    wordLadder(words, "child", "adult");
}

main();
