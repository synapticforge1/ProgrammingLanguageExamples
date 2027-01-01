// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): prints Python's list format (single-quoted strings, parenthesised pairs) instead of JSON, to match main_py.py.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
type Match = string | [number, number];

function multisplit(text: string, sep: string[]): Match[] {
  let lastmatch = 0;
  let i = 0;
  const matches: Match[] = [];

  while (i < text.length) {
    let matched = false;
    for (let j = 0; j < sep.length; j++) {
      const s = sep[j];
      if (text.startsWith(s, i)) {
        if (i > lastmatch) {
          matches.push(text.substring(lastmatch, i));
        }
        // Match Python's (index, position) tuple format
        matches.push([j, i]);
        lastmatch = i + s.length;
        i += s.length;
        matched = true;
        break;
      }
    }
    if (!matched) {
      i += 1;
    }
  }

  if (i > lastmatch) {
    matches.push(text.substring(lastmatch, i));
  }
  return matches;
}

function show(ms: Match[]): string {
  return "[" + ms.map((m) => typeof m === "string" ? `'${m}'` : `(${m[0]}, ${m[1]})`).join(", ") + "]";
}

// Main execution
console.log(show(multisplit("a!===b=!=c", ["==", "!=", "="])));
console.log(show(multisplit("a!===b=!=c", ["!=", "==", "="])));
