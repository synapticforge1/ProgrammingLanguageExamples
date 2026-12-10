// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import * as fs from 'node:fs';
import * as path from 'node:path';
import { fileURLToPath } from 'node:url';

const letters: string[] = Array.from({ length: 26 }, (_, i) => String.fromCharCode(97 + i));
const offset: number = 'a'.charCodeAt(0);

function countLetters(filePath: string): number[] {
    const results: number[] = new Array(letters.length).fill(0);
    const fileContent: string = fs.readFileSync(filePath, 'utf-8');
    
    fileContent.split('\n').forEach(line => {
        line.split('').forEach(char => {
            const lowercaseChar = char.toLowerCase();
            if (letters.includes(lowercaseChar)) {
                results[lowercaseChar.charCodeAt(0) - offset]++;
            }
        });
    });
    
    return results;
}

(function main() {
    const __filename = fileURLToPath(import.meta.url);
    const __dirname = path.dirname(__filename);
    const sourceData = path.join(__dirname, 'rsc/unixdict.txt');
    const letterCounts = countLetters(sourceData);
    
    let output = '';
    letterCounts.forEach((count, index) => {
        output += `${String.fromCharCode(97 + index)}=${count}\n`;
    });
    console.log(output.trim());
})()