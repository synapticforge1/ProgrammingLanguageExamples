// SPDX-License-Identifier: MIT
// Header audit (H49): everything committed says whose it is and under which licence.
// usage: bun scripts/headers.ts [--list]      exits 1 when a file breaks a rule; --list names every file checked
// - scripts/: every .ts opens with the MIT SPDX line (scripts/LICENSE) within its first 3 lines.
// - Example folders that are complete (as scripts/status.ts counts them): every main_<lang> file carries the
//   header of cmem/working-rules.md. In a Rosetta Code folder (its ATTRIBUTION.md links a rosettacode.org task),
//   the header's first line names "Rosetta Code:" and the task URL, and the comment lines after it (up to 4) say
//   "See ATTRIBUTION.md." In a folder not derived from Rosetta Code, the header must name a source or "original".
//   A runner line (#!...), a cargo-script frontmatter (--- ... ---), a PEP 723 `# /// script` block and blank lines
//   before the header are skipped.
// Folders that are not complete (W16, W17) are not checked: their headers are written when they are converted.
import { readdirSync, readFileSync, existsSync } from "node:fs";
import { join, relative } from "node:path";
import { REPO, LANG_FILES, langFile } from "./lib/paths.ts";
import { EXCEPTIONS } from "./lib/exceptions.ts";

const SPDX = "SPDX-License-Identifier: MIT";
const SKIP = new Set([".git", "scripts", "cmem", "node_modules"]);
const list = process.argv.includes("--list");
const problems: string[] = [];
let checked = 0;

const rel = (p: string) => relative(REPO, p).replace(/\\/g, "/");
const lines = (p: string) => readFileSync(p, "utf8").replace(/^\uFEFF/, "").split(/\r?\n/);

// scripts/
function scripts(dir: string) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    const p = join(dir, e.name);
    if (e.isDirectory()) scripts(p);
    else if (e.name.endsWith(".ts")) {
      checked++; if (list) console.log(rel(p));
      if (!lines(p).slice(0, 3).some(l => l.includes(SPDX))) problems.push(`${rel(p)}: no "${SPDX}" line in lines 1-3`);
    }
  }
}

const COMMENT = /^\s*(\/\/|#|;;|--|\/\*|\*|\(\*|\{-|%)/;

/** The header: its first line, and the comment lines that follow it (at most 4), past a runner line, a
 *  cargo-script frontmatter, a PEP 723 `# /// script` block and blank lines. */
function header(p: string): [string, string] {
  const ls = lines(p); let i = 0;
  if (ls[i]?.startsWith("#!")) i++;
  if (ls[i]?.trim() === "---") { i++; while (i < ls.length && ls[i].trim() !== "---") i++; i++; }
  if (ls[i]?.trim() === "# /// script") { i++; while (i < ls.length && ls[i].trim() !== "# ///") i++; i++; }
  while (i < ls.length && ls[i].trim() === "") i++;
  const rest: string[] = [];
  let block = /^\s*\/\*/.test(ls[i] ?? "") && !(ls[i] ?? "").includes("*/"); // inside a /* ... */ header
  for (let j = i + 1; j < ls.length && j <= i + 4 && (block || COMMENT.test(ls[j])); j++) {
    rest.push(ls[j]);
    if (block && ls[j].includes("*/")) block = false;
  }
  return [ls[i] ?? "", rest.join(" ")];
}

function folder(dir: string, files: string[]) {
  const path = rel(dir);
  const attr = join(dir, "ATTRIBUTION.md");
  const rc = existsSync(attr) && /https?:\/\/rosettacode\.org\/wiki\//.test(readFileSync(attr, "utf8"));
  for (const f of files.filter(f => f.startsWith("main_")).sort()) {
    const p = join(dir, f); checked++; if (list) console.log(rel(p));
    const [l1, l2] = header(p);
    if (rc) {
      if (!/Rosetta Code: .+ - https?:\/\/rosettacode\.org\/wiki\//.test(l1)) problems.push(`${path}/${f}: line 1 does not name the Rosetta Code task and URL`);
      else if (!/See ATTRIBUTION\.md/.test(l2)) problems.push(`${path}/${f}: the header does not say "See ATTRIBUTION.md."`);
    } else if (!/original|Original|Transliterated from|Based on|Adapted from|ATTRIBUTION\.md|written for this collection/i.test(l1 + " " + l2)) {
      problems.push(`${path}/${f}: lines 1-2 name no source (non-Rosetta Code folder)`);
    }
  }
}

function examples(dir: string) {
  const ents = readdirSync(dir, { withFileTypes: true });
  const files = ents.filter(e => e.isFile()).map(e => e.name);
  if (files.includes("ATTRIBUTION.md") || files.some(f => f.startsWith("main_"))) {
    const path = rel(dir); const have = new Set(files);
    const complete = Object.keys(LANG_FILES).every(l => langFile(have, l) || EXCEPTIONS[path]?.exempt?.[l]);
    if (complete) folder(dir, files);
    return;
  }
  for (const e of ents) if (e.isDirectory() && !SKIP.has(e.name)) examples(join(dir, e.name));
}

scripts(join(REPO, "scripts"));
for (const e of readdirSync(REPO, { withFileTypes: true })) if (e.isDirectory() && /^\d\d_/.test(e.name)) examples(join(REPO, e.name));
for (const p of problems) console.log(p);
console.log(problems.length === 0 ? `headers: all ${checked} files hold` : `headers: ${problems.length} problems in ${checked} files`);
process.exit(problems.length === 0 ? 0 : 1);
