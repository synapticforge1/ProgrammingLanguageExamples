// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_ts/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import { mkdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
function removeWork() {
  for (let i = 0; i < 50; i++) {
    try {
      rmSync("work_ts", { recursive: true });
    } catch { /* missing, or held for a moment */ }
    try {
      statSync("work_ts");
    } catch {
      return;
    }
    Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 20);
  }
  throw new Error("cannot remove work_ts");
}

removeWork();
mkdirSync("work_ts", { recursive: true });

writeFileSync("work_ts/filename.txt", "Old content, longer than the new text.");
console.log(`wrote filename.txt (${statSync("work_ts/filename.txt").size} bytes)`);

writeFileSync("work_ts/filename.txt", "Sample text.");
console.log(`overwrote filename.txt (${statSync("work_ts/filename.txt").size} bytes)`);

console.log("read back: " + readFileSync("work_ts/filename.txt", "utf8"));
removeWork();
