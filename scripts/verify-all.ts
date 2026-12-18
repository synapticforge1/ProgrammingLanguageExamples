// SPDX-License-Identifier: MIT
// The gate: run scripts/verify.ts on every complete example folder (a file for every language present), a few at a time.
// usage: bun scripts/verify-all.ts [pathPrefix] [--jobs N]      (default: every category, 3 jobs)
// Prints one summary line per folder and a total; exits 1 if any folder has a language that is not "pass".
// Each folder's build dir is removed afterwards (scripts/clean.ts), keeping its result in cmem/local/results/.
import { readdirSync } from "node:fs";
import { join, relative } from "node:path";
import { REPO, LANG_FILES, langFile } from "./lib/paths.ts";

const args = process.argv.slice(2);
const jobsAt = args.indexOf("--jobs");
const JOBS = jobsAt >= 0 ? Number(args[jobsAt + 1]) : 3;
const prefix = args.find((a, i) => !a.startsWith("--") && i !== jobsAt + 1) ?? "";
const SKIP = new Set([".git", "scripts", "cmem", "node_modules"]);

function complete(dir: string, out: string[]) {
  const ents = readdirSync(dir, { withFileTypes: true });
  const files = new Set(ents.filter(e => e.isFile()).map(e => e.name));
  if (Object.keys(LANG_FILES).every(l => langFile(files, l))) { out.push(dir); return; }
  for (const e of ents) if (e.isDirectory() && !SKIP.has(e.name)) complete(join(dir, e.name), out);
}
const folders: string[] = []; complete(REPO, folders);
const todo = folders.map(f => relative(REPO, f).replace(/\\/g, "/")).filter(f => f.startsWith(prefix)).sort();
console.log(`${todo.length} complete folders, ${JOBS} at a time`);

const failed: string[] = [];
let next = 0;
async function worker() {
  while (next < todo.length) {
    const f = todo[next++];
    const p = Bun.spawn(["bun", join(REPO, "scripts", "verify.ts"), f], { cwd: REPO, stdout: "pipe", stderr: "pipe",
      env: { ...process.env, VERIFY_SHOW: "0" } });
    const out = (await new Response(p.stdout).text()).trim();
    const code = await p.exited;
    Bun.spawnSync(["bun", join(REPO, "scripts", "clean.ts"), f], { cwd: REPO, stdout: "ignore", stderr: "ignore" });
    console.log(`${code === 0 ? "ok  " : "FAIL"} ${f}: ${out.split(" => ")[1] ?? out}`);
    if (code !== 0) failed.push(f);
  }
}
await Promise.all(Array.from({ length: JOBS }, worker));
console.log(`\n${todo.length - failed.length}/${todo.length} folders pass${failed.length ? "; failing: " + failed.join(", ") : ""}`);
process.exit(failed.length ? 1 : 0);
