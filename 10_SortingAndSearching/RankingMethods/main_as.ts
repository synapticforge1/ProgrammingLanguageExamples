// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Entry {
  constructor(public score: i32, public name: string) {}
}

// Index of the last entry that ties with entry n.
function tieEnd(list: Entry[], n: i32): i32 {
  let end = n;
  while (end + 1 < list.length && list[end + 1].score == list[n].score) end++;
  return end;
}

// Standard Competition Ranking (1224)
function scRank(list: Entry[], start: i32): f64[] {
  const r = new Array<f64>(list.length);
  let lastRank = start;
  for (let i = 0; i < list.length; i++) {
    if (i == 0 || list[i].score != list[i - 1].score) lastRank = i + start;
    r[i] = lastRank;
  }
  return r;
}

// Modified Competition Ranking (1334)
function mcRank(list: Entry[], start: i32): f64[] {
  const r = new Array<f64>(list.length);
  let n = 0;
  while (n < list.length) {
    const end = tieEnd(list, n);
    for (let k = n; k <= end; k++) r[k] = end + start;
    n = end + 1;
  }
  return r;
}

// Dense Ranking (1223)
function dRank(list: Entry[], start: i32): f64[] {
  const r = new Array<f64>(list.length);
  let rank = start - 1;
  for (let i = 0; i < list.length; i++) {
    if (i == 0 || list[i].score != list[i - 1].score) rank++;
    r[i] = rank;
  }
  return r;
}

// Ordinal Ranking (1234)
function oRank(list: Entry[], start: i32): f64[] {
  const r = new Array<f64>(list.length);
  for (let i = 0; i < list.length; i++) r[i] = i + start;
  return r;
}

// Fractional Ranking (1, 2.5, 2.5, 5)
function fRank(list: Entry[], start: i32): f64[] {
  const r = new Array<f64>(list.length);
  let n = 0;
  while (n < list.length) {
    const end = tieEnd(list, n);
    const mean = <f64>(n + end) / 2.0 + <f64>start;
    for (let k = n; k <= end; k++) r[k] = mean;
    n = end + 1;
  }
  return r;
}

// AssemblyScript has no toFixed: format with one decimal by hand.
function fixed1(x: f64): string {
  const tenths = <i32>Math.round(x * 10.0);
  return (tenths / 10).toString() + "." + (tenths % 10).toString();
}

function show(name: string, list: Entry[], ranks: f64[]): void {
  console.log("\n" + name + ":");
  for (let i = 0; i < list.length; i++) {
    const rankStr = name == "fRank" ? fixed1(ranks[i]) : (<i32>ranks[i]).toString();
    console.log("  " + rankStr.padStart(3) + ", [" + list[i].score.toString() + ", '" + list[i].name + "']");
  }
}

const scores: Entry[] = [
  new Entry(44, "Solomon"), new Entry(42, "Jason"), new Entry(42, "Errol"),
  new Entry(41, "Garry"), new Entry(41, "Bernard"), new Entry(41, "Barry"), new Entry(39, "Stephen"),
];

console.log("\nScores to be ranked (best first):");
for (let i = 0; i < scores.length; i++) {
  console.log("        " + scores[i].score.toString() + " " + scores[i].name);
}
show("scRank", scores, scRank(scores, 1));
show("mcRank", scores, mcRank(scores, 1));
show("dRank", scores, dRank(scores, 1));
show("oRank", scores, oRank(scores, 1));
show("fRank", scores, fRank(scores, 1));
