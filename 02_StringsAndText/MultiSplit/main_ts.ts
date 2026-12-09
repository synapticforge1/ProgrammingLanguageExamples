// multisplit.ts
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

// Main execution
if (import.meta.main) {
  console.log(JSON.stringify(multisplit("a!===b=!=c", ["==", "!=", "="])));
  console.log(JSON.stringify(multisplit("a!===b=!=c", ["!=", "==", "="])));
}