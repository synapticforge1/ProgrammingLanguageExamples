// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function show(s: i32[]): string {
  let out = "[";
  for (let i = 0; i < s.length; i++) {
    if (i > 0) out += ", ";
    out += s[i].toString();
  }
  return out + "]";
}

function showSets(ss: i32[][]): string {
  let out = "[";
  for (let i = 0; i < ss.length; i++) {
    if (i > 0) out += ", ";
    out += show(ss[i]);
  }
  return out + "]";
}

function powersetlist(s: i32[]): i32[][] {
  let r: i32[][] = [[]];
  for (let k = 0; k < s.length; k++) {
    const e = s[k];
    console.log("r: " + showSets(r).padEnd(55) + " e: " + e.toString());
    const n = r.length;
    for (let i = 0; i < n; i++) {
      const x = r[i].slice(0);
      x.push(e);
      r.push(x);
    }
  }
  return r;
}

const s: i32[] = [0, 1, 2, 3];
console.log("\npowersetlist(" + show(s) + ") =\n  " + showSets(powersetlist(s)));
