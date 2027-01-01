// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { readFileSync } from 'node:fs';

function findAnagrams(wordList: string[]): Map<string, string[]> {
    const anagrams = new Map<string, string[]>();
    for (const word of wordList) {
        const key = word.split('').sort().join('');
        if (!anagrams.has(key)) anagrams.set(key, []);
        anagrams.get(key)!.push(word);
    }
    for (const [k, v] of [...anagrams]) {
        if (v.length < 2) anagrams.delete(k);
    }
    return anagrams;
}

function isDeranged(w1: string, w2: string): boolean {
    for (let c = 0; c < w1.length; c++) {
        if (w1[c] === w2[c]) return false;
    }
    return true;
}

function findDerangedAnagrams(anagrams: Map<string, string[]>): string[][] {
    const deranged: string[][] = [];
    for (const anas of anagrams.values()) {
        for (let a = 0; a < anas.length; a++) {
            for (let b = a + 1; b < anas.length; b++) {
                if (isDeranged(anas[a], anas[b])) deranged.push([anas[a], anas[b]]);
            }
        }
    }
    return deranged;
}

function findLongestDerangedPair(danas: string[][]): string[] {
    let longestPair = danas[0];
    for (const d of danas) {
        if (d[0].length > longestPair[0].length) longestPair = d;
    }
    return longestPair;
}

const wordList = readFileSync('rsc/unixdict.txt', 'utf8').split(/\s+/);
console.log(findLongestDerangedPair(findDerangedAnagrams(findAnagrams(wordList))).join(' '));
