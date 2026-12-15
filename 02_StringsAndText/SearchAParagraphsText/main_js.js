// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");
const rawText = fs.readFileSync("rsc/Traceback.txt", "utf8").replace(/\r\n/g, "\n");
for (const p of rawText.split("\n\n")) {
  if (p.includes("SystemError")) {
    const index = p.indexOf("Traceback (most recent call last):");
    if (index !== -1) {
      console.log(p.substring(index));
      console.log("----------------");
    }
  }
}
