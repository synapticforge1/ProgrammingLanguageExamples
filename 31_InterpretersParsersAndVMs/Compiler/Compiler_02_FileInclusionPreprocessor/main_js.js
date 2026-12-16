// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads argv[1] or input.txt.
const fs = require("fs");

const infile = process.argv.length > 2 ? process.argv[2] : "input.txt";

function includefile(s) {
  try {
    const m = /(\s)include\("([^"]+)"\)(\s)/.exec(s);
    return m[1] + fs.readFileSync(m[2], "utf8") + m[3];
  } catch (y) {
    console.error("Warning: " + y.message);
    return s;
  }
}

const input = fs.readFileSync(infile, "utf8");
process.stdout.write(input.replace(/\sinclude\("[^"]+"\)\s/g, includefile));
