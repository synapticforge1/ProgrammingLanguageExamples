// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): wrap options indent "" and trim true, matching main_py.py (word-wrap indented each line by two spaces and kept trailing spaces).
// @ts-ignore
import wrap from "npm:word-wrap@1.2.5";

const txt = `Reformat the single paragraph in 'text' to fit in lines of no more
than 'width' columns, and return a new string containing the entire
wrapped paragraph.  As with wrap(), tabs are expanded and other
whitespace characters converted to space.  See TextWrapper class for
available keyword args to customize wrapping behaviour.`;

// Note: word-wrap treats existing newlines as hard breaks, 
// so we normalize the string to a single line first to match Python's fill()
const normalizedTxt = txt.replace(/\n/g, " ");

console.log(wrap(normalizedTxt, { width: 75, indent: "", trim: true }));
console.log("");
console.log(wrap(normalizedTxt, { width: 45, indent: "", trim: true }));
console.log("");
console.log(wrap(normalizedTxt, { width: 85, indent: "", trim: true }));