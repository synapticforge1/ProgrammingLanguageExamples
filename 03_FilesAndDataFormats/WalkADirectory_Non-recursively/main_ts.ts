// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Transliterated from main_py.py (the Rosetta Code JavaScript solution needs Windows WScript and ActiveX). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { readdirSync } from "node:fs";

const names: string[] = [];
for (const entry of readdirSync("rsc", { withFileTypes: true })) {
  if (entry.name.endsWith(".mp3")) {
    names.push(entry.name);
  }
}
names.sort();
for (const name of names) {
  console.log(name);
}
