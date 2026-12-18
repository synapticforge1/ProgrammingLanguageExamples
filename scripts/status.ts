// SPDX-License-Identifier: MIT
// Progress of the 18-language conversion, per category.
// usage: bun scripts/status.ts [--folders]     --folders also lists every example folder that is not complete
// An example folder is a directory holding ATTRIBUTION.md or any main_<lang> file; other directories are walked.
// "complete" = a file for every language of LANG_FILES present (TinyGo may use main_go.go, D27), or the language exempt
// for that folder in scripts/lib/exceptions.ts (D63) (it does not run them; scripts/verify.ts does that).
import { readdirSync } from "node:fs";
import { join, relative } from "node:path";
import { REPO, LANG_FILES, langFile } from "./lib/paths.ts";
import { EXCEPTIONS } from "./lib/exceptions.ts";

const SKIP = new Set([".git", "scripts", "cmem", "node_modules"]);
const showFolders = process.argv.includes("--folders");
type Ex = { path: string; have: number; missing: string[] };

function examples(dir: string, out: Ex[]) {
  const ents = readdirSync(dir, { withFileTypes: true });
  const files = new Set(ents.filter(e => e.isFile()).map(e => e.name));
  if (files.has("ATTRIBUTION.md") || [...files].some(f => f.startsWith("main_"))) {
    const path = relative(REPO, dir).replace(/\\/g, "/");
    const missing = Object.keys(LANG_FILES).filter(l => !langFile(files, l) && !EXCEPTIONS[path]?.exempt?.[l]);
    out.push({ path, have: Object.keys(LANG_FILES).length - missing.length, missing });
    return;
  }
  for (const e of ents) if (e.isDirectory() && !SKIP.has(e.name)) examples(join(dir, e.name), out);
}

const cats = readdirSync(REPO, { withFileTypes: true }).filter(e => e.isDirectory() && /^\d\d_/.test(e.name)).map(e => e.name).sort();
let total = 0, done = 0;
console.log("category\texamples\tcomplete\tmissing files");
for (const c of cats) {
  const ex: Ex[] = []; examples(join(REPO, c), ex);
  const complete = ex.filter(e => e.missing.length === 0).length;
  const missing = ex.reduce((a, e) => a + e.missing.length, 0);
  total += ex.length; done += complete;
  console.log(`${c}\t${ex.length}\t${complete}\t${missing}`);
  if (showFolders) for (const e of ex) if (e.missing.length) console.log(`    ${e.path}  (${e.have}/${Object.keys(LANG_FILES).length}; missing ${e.missing.join(" ")})`);
}
console.log(`TOTAL\t${total}\t${done}`);
