// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { readdirSync } from "node:fs";

const root = "rsc/music";
const found: string[] = [];

function walk(dir: string, rel: string): void {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = rel === "" ? entry.name : `${rel}/${entry.name}`;
    if (entry.isDirectory()) {
      walk(`${dir}/${entry.name}`, path);
    } else if (entry.name.endsWith(".mp3")) {
      found.push(path);
    }
  }
}

walk(root, "");
found.sort((a, b) => (a < b ? -1 : a > b ? 1 : 0));
for (const path of found) console.log(path);
