// SPDX-License-Identifier: MIT
// Remove superseded or placeholder old files from an example folder after scripts/verify.ts has run on it.
// usage: bun scripts/cleanup.ts <exampleFolder> [--run]      (without --run it only lists what it would delete)
// An old source file for language L is deleted when main_L passed verification, or when it is a placeholder
// (empty, the pasted Ackermann C template, or C code in a non-C file). Stray build output is deleted.
// Everything else is kept and listed. Deletions are appended to cmem/local/cleanup_log.txt (gitignored).
import { readdirSync, statSync, readFileSync, unlinkSync, appendFileSync, existsSync, mkdirSync } from "node:fs";
import { join, resolve, extname, relative } from "node:path";
import { BUILD_ROOT, LOCAL, REPO, folderKey } from "./lib/paths.ts";
import { EXCEPTIONS } from "./lib/exceptions.ts";

if (!process.argv[2]) { console.error("usage: bun scripts/cleanup.ts <exampleFolder> [--run]"); process.exit(2); }
const folder = resolve(process.argv[2]); const RUN = process.argv[3] === "--run";
const res = join(BUILD_ROOT, folderKey(folder), "result.json");
if (!existsSync(res)) { console.error("run scripts/verify.ts on this folder first"); process.exit(1); }
const results: Record<string, { status: string }> = JSON.parse(readFileSync(res, "utf8")).results;
const passed = (l: string) => results[l]?.status === "pass";
// D78: an old .js copy counts as superseded once main_ts passes (TypeScript covers it).
const EXT: Record<string, string> = { ".c": "c", ".cpp": "cpp", ".cc": "cpp", ".dart": "dart", ".go": "go", ".kt": "kt", ".java": "java",
  ".py": "py", ".rs": "rs", ".zig": "zig", ".swift": "swift", ".cs": "cs", ".v": "v", ".vsh": "v", ".ts": "ts", ".js": "ts", ".mojo": "mojo",
  ".jl": "jl", ".nu": "nu", ".vala": "vala",
  ".c3": "c3", ".odin": "odin", ".d": "d", ".fsx": "fsx", ".gr": "grain" };
const JUNK = new Set([".exe", ".pdb", ".jar", ".ilk", ".obj", ".o"]);
const KEEP = new Set(["ATTRIBUTION.md", "PROVENANCE.md", "expected_output.txt"]);
// D45, D85: a source file that a prebuild step or library in scripts/lib/exceptions.ts names (a host, a C library) is kept.
const exc = EXCEPTIONS[relative(REPO, folder).replace(/\\/g, "/")];
for (const step of exc?.prebuild ?? []) for (const a of step) KEEP.add(a);
if (exc?.library) KEEP.add(exc.library.source);
if (exc?.webviewSource) KEEP.add(exc.webviewSource);

const del: string[] = [], kept: string[] = [];
// A source file that a main_ file names (e.g. main_ts.ts starting worker.ts) is part of that program: keep it.
// Header lines (they end with "See ATTRIBUTION.md.") only name a source file as provenance, so they do not count.
const mains = readdirSync(folder).filter(f => f.startsWith("main_"))
  .map(f => [f, readFileSync(join(folder, f), "utf8").split("\n").filter(l => !l.includes("ATTRIBUTION.md")).join("\n")]);
for (const f of readdirSync(folder)) {
  const p = join(folder, f);
  if (!statSync(p).isFile() || KEEP.has(f) || f.startsWith("main_")) continue;
  const ext = extname(f).toLowerCase();
  if (JUNK.has(ext)) { del.push(`${f} (build output)`); continue; }
  const lang = EXT[ext];
  if (!lang) { kept.push(`${f} (not a source file)`); continue; }
  // Whole-name match only: "_c.c" must not match inside "main_c.c".
  const named = new RegExp(`(^|[^A-Za-z0-9_.])${f.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}($|[^A-Za-z0-9_])`);
  const user = mains.find(([, t]) => named.test(t));
  if (user) { kept.push(`${f} (used by ${user[0]})`); continue; }
  const text = readFileSync(p, "utf8");
  const placeholder = text.trim().length === 0 ? "empty"
    : /int ack\(int m, int n\)/.test(text) && lang !== "c" ? "Ackermann template"
    : lang !== "c" && lang !== "cpp" && /#include\s*</.test(text) ? "C code in non-C file"
    : null;
  if (placeholder) del.push(`${f} (placeholder: ${placeholder})`);
  else if (passed(lang)) del.push(`${f} (superseded by passing main_${lang})`);
  else kept.push(`${f} (real-looking ${lang} code; main_${lang} ${results[lang]?.status ?? "not verified"})`);
}
if (RUN) mkdirSync(LOCAL, { recursive: true });
for (const d of del) {
  const f = d.replace(/ \(.*$/, "");
  if (RUN) { unlinkSync(join(folder, f)); appendFileSync(join(LOCAL, "cleanup_log.txt"), `${relative(REPO, join(folder, f))}\t${d}\n`); }
}
const list = (a: string[]) => a.length ? "\n    " + a.join("\n    ") : "none";
console.log(`${relative(REPO, folder)}\n  ${RUN ? "deleted" : "would delete"}: ${list(del)}\n  kept: ${list(kept)}`);
