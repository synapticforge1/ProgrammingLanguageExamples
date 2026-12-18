// SPDX-License-Identifier: MIT
// Fetch the Rosetta Code solutions for every example folder under a path prefix.
// usage: bun scripts/rcfetch.ts <pathPrefix>          e.g. bun scripts/rcfetch.ts 07_SoftwareLicensing
// Reads the folder -> task index in ATTRIBUTION.md and writes <WORK>/rc_code/<folder>/<lang>.md (every code block of that
// language's section, plus the page's first output block) and _task_<title>.wiki (the task text).
// Rosetta Code serves a "Checking your connection" bot page after bulk fetching: requests are 1.5 s apart and the
// script stops (exit 2) when that page appears. Try again hours later.
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { join } from "node:path";
import { REPO, RC_CODE } from "./lib/paths.ts";

const prefix = process.argv[2];
if (!prefix) { console.error("usage: bun scripts/rcfetch.ts <pathPrefix>"); process.exit(2); }
const HEAD: Record<string, string[]> = { c: ["C"], cpp: ["C++"], dart: ["Dart"], go: ["Go"], kt: ["Kotlin"], java: ["Java"],
  py: ["Python"], rs: ["Rust"], zig: ["Zig"], swift: ["Swift"], cs: ["C sharp", "C#", "C_sharp"], v: ["V (Vlang)", "V"],
  // D78: js is fetched only as a source for TypeScript (JavaScript is not one of the 24 languages).
  ts: ["TypeScript"], js: ["JavaScript"], wasm: ["WebAssembly"], jl: ["Julia"], nu: ["Nu"], vala: ["Vala"],
  c3: ["C3"], odin: ["Odin"], d: ["D"], fsx: ["F Sharp", "F#"], mojo: ["Mojo"], grain: ["Grain"] };
const rows = [...readFileSync(join(REPO, "ATTRIBUTION.md"), "utf8").matchAll(/^\| `([^`]+)` \| (.+) \|$/gm)]
  .filter(m => m[1].startsWith(prefix)).map(m => ({ path: m[1], tasks: [...m[2].matchAll(/\[([^\]]+)\]\(/g)].map(x => x[1]) }));
if (!rows.length) { console.error(`no folder in ATTRIBUTION.md starts with ${prefix}`); process.exit(1); }
const UA = { "User-Agent": "examples-attribution-script/1.0" };
const summary: string[] = [];
for (const r of rows) {
  const name = r.path.split("/").pop()!; const dir = join(RC_CODE, name); mkdirSync(dir, { recursive: true });
  const found: string[] = [];
  for (const t of r.tasks) {
    const url = `https://rosettacode.org/w/index.php?title=${encodeURIComponent(t.replace(/ /g, "_"))}&action=raw`;
    const wt = await (await fetch(url, { headers: UA })).text(); await Bun.sleep(1500);
    if (/^\s*<!DOCTYPE html|Checking your connection/i.test(wt)) { console.error(`BLOCKED by the bot check at "${t}"; try later`); process.exit(2); }
    writeFileSync(join(dir, "_task_" + t.replace(/[^\w]+/g, "_") + ".wiki"), wt.split(/\n=={{header\|/)[0]);
    const parts = wt.split(/\n(?==={{header\|)/);
    for (const [lang, heads] of Object.entries(HEAD)) {
      // A heading may carry a display name: =={{header|F Sharp|F#}}==
      const sec = parts.find(p => heads.some(h => p.startsWith(`=={{header|${h}}}`) || p.startsWith(`=={{header|${h}|`)));
      if (!sec) continue;
      const blocks = [...sec.matchAll(/<(syntaxhighlight|lang)[^>]*>([\s\S]*?)<\/\1>/g)].map(m => m[2].trim());
      const outs = [...sec.matchAll(/<pre[^>]*>([\s\S]*?)<\/pre>/g)].map(m => m[1].trim());
      if (!blocks.length) continue;
      writeFileSync(join(dir, `${lang}.md`), `# ${t} — ${heads[0]} (from Rosetta Code, GFDL 1.3)\n\n` +
        blocks.map((b, i) => `## code block ${i + 1}\n\`\`\`\n${b}\n\`\`\``).join("\n\n") +
        (outs.length ? `\n\n## output shown on page\n\`\`\`\n${outs[0].slice(0, 3000)}\n\`\`\`` : "") + "\n");
      found.push(lang);
    }
  }
  summary.push(`${name}: ${found.join(" ")}`);
}
console.log(summary.join("\n"));
