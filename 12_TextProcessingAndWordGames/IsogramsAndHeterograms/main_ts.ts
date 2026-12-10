// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import * as fs from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

// 1. Cross-runtime path resolution
const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);
const filePath = join(__dirname, "rsc", "unixdict.txt");

// 2. Reading and cleaning words
// Fixed: Explicit type 'string' added to 'line'
const content = fs.readFileSync(filePath, "utf-8");
const words: string[] = content.split("\n").map((line: string) => line.trim());

// 3. Logic for grouping isograms
const isograms: Record<number, string[]> = {};

for (const word of words) {
    if (!word) continue;
    
    const charCounts = new Map<string, number>();
    for (const char of word.toLowerCase()) {
        charCounts.set(char, (charCounts.get(char) || 0) + 1);
    }
    
    const counts = Array.from(charCounts.values());
    const uniqueCounts = new Set(counts);
    
    const key = uniqueCounts.size === 1 ? counts[0] : null;
    
    if (key) {
        if (!(key in isograms)) {
            isograms[key] = [];
        }
        isograms[key].push(word);
    }
}

// 4. Sorting logic (Descending length, then alphabetical)
for (const key in isograms) {
    isograms[key].sort((a, b) => b.length - a.length || (a < b ? -1 : a > b ? 1 : 0));
}

const keys = Object.keys(isograms).map(Number).sort((a, b) => b - a);

// 5. Printing results to match Python/Rust output
for (const k of keys) {
    if (k > 1) {
        // Python-style list: ['a', 'b']
        console.log(`(${isograms[k].length}) ${k}-isograms: [${isograms[k].map(w => `'${w}'`).join(", ")}]`);
    }
}

const minChars = 10;
const largeHeterograms = (isograms[1] || []).filter((word: string) => word.length > minChars);

console.log(`\n(${largeHeterograms.length}) heterograms with more than ${minChars} chars:`);
console.log("[" + largeHeterograms.map(w => `'${w}'`).join(", ") + "]");