import * as http from 'node:http';

const url = 'http://wiki.puzzlers.org/pub/wordlists/unixdict.txt';

http.get(url, (res) => {
    let data = '';
    res.on('data', (chunk) => {
        data += chunk;
    });
    res.on('end', () => {
        const words = data.split('\n');
        const anagram: Map<string, string[]> = new Map();
        for (const word of words) {
            const sortedWord = word.split('').sort().join('');
            if (!anagram.has(sortedWord)) {
                anagram.set(sortedWord, []);
            }
            anagram.get(sortedWord)?.push(word);
        }
        let count = 0;
        for (const ana of anagram.values()) {
            if (ana.length >= count) {
                console.log(ana);
            }
        }
    });
}).on('error', (err) => {
    console.error(err);
});