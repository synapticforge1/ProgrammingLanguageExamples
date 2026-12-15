// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function removeComments(line: string, sep: string): string {
  for (const s of sep) {
    const i = line.indexOf(s);
    if (i >= 0) {
      line = line.slice(0, i);
    }
  }
  return line.trim();
}

console.log(removeComments("apples ; pears # and bananas", ";#"));
console.log(removeComments("apples ; pears # and bananas", "!"));
