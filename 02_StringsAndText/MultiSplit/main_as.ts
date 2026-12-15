// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function multisplit(text: string, sep: Array<string>): string {
  const matches = new Array<string>();
  let lastmatch = 0;
  let i = 0;
  while (i < text.length) {
    let matched = false;
    for (let j = 0; j < sep.length; j++) {
      const s = sep[j];
      if (text.startsWith(s, i)) {
        if (i > lastmatch) {
          matches.push("'" + text.substring(lastmatch, i) + "'");
        }
        matches.push("(" + j.toString() + ", " + i.toString() + ")");
        i += s.length;
        lastmatch = i;
        matched = true;
        break;
      }
    }
    if (!matched) i++;
  }
  if (i > lastmatch) {
    matches.push("'" + text.substring(lastmatch, i) + "'");
  }
  return "[" + matches.join(", ") + "]";
}

console.log(multisplit("a!===b=!=c", ["==", "!=", "="]));
console.log(multisplit("a!===b=!=c", ["!=", "==", "="]));
