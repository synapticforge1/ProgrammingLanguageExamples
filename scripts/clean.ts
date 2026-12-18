// SPDX-License-Identifier: MIT
// Free the disk space used while verifying an example folder.
// usage: bun scripts/clean.ts <exampleFolder>   removes that folder's build dir (its Zig cache included)
//                                               and its Swift/Vala binaries in WSL /tmp
//        bun scripts/clean.ts --all             empties <WORK>/build and <WORK>/rc_code and all WSL /tmp verify binaries
// The verify result is kept: result.json is copied to cmem/local/results/<folder key>.json first.
import { rmSync, existsSync, mkdirSync, copyFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import { BUILD_ROOT, RC_CODE, RESULTS, folderKey } from "./lib/paths.ts";

function cleanOne(key: string) {
  const dir = join(BUILD_ROOT, key);
  if (existsSync(join(dir, "result.json"))) {
    mkdirSync(RESULTS, { recursive: true });
    copyFileSync(join(dir, "result.json"), join(RESULTS, key + ".json"));
  }
  rmSync(dir, { recursive: true, force: true });
}

const arg = process.argv[2];
if (!arg) { console.error("usage: bun scripts/clean.ts <exampleFolder> | --all"); process.exit(2); }
let wslCmd: string;
if (arg === "--all") {
  if (existsSync(BUILD_ROOT)) for (const k of readdirSync(BUILD_ROOT)) cleanOne(k);
  rmSync(RC_CODE, { recursive: true, force: true });
  wslCmd = "rm -rf /tmp/vswift /tmp/vvala";
  console.log("removed all build dirs and fetched Rosetta Code pages");
} else {
  const key = folderKey(arg);
  cleanOne(key);
  wslCmd = `rm -f /tmp/vswift/${key} /tmp/vvala/${key}`;
  console.log(`removed build dir for ${arg}`);
}
if (process.platform === "win32")
  Bun.spawnSync(["wsl.exe", "-d", "Ubuntu", "-e", "bash", "-c", wslCmd], { stdout: "ignore", stderr: "ignore" });
