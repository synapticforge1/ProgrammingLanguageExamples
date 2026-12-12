// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const MAXN: i32 = 7;
const ALPHABET: string = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";

// All arrangements of the first k characters of s by position, in lexicographic index order.
function permute(s: string, k: i32, prefix: string, used: Array<bool>, out: Array<string>): void {
  if (prefix.length == k) {
    out.push(prefix);
    return;
  }
  for (let i: i32 = 0; i < k; i++) {
    if (used[i]) continue;
    used[i] = true;
    permute(s, k, prefix + s.charAt(i), used, out);
    used[i] = false;
  }
}

function permutations(s: string, k: i32): Array<string> {
  const out = new Array<string>();
  const used = new Array<bool>(k);
  permute(s, k, "", used, out);
  return out;
}

function allPerms(n: i32): Array<string> {
  return permutations(ALPHABET.substring(0, n), n);
}

function check(sp: string, perms: Array<string>): void {
  for (let i = 0; i < perms.length; i++) {
    if (!sp.includes(perms[i])) throw new Error("Not all permutations are included in the result");
  }
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
function sPerm0(n: i32): string {
  const perms = allPerms(n);
  let sp = perms[0];
  const toFind = new Set<string>();
  for (let i = 1; i < perms.length; i++) toFind.add(perms[i]);

  while (toFind.size > 0) {
    let found = false;
    for (let skip: i32 = 1; skip < n && !found; skip++) {
      const trialAdds = permutations(sp.substring(sp.length - n, sp.length - n + skip), skip);
      const tail = sp.substring(sp.length - (n - skip));
      for (let t = 0; t < trialAdds.length; t++) {
        const trialPerm = tail + trialAdds[t];
        if (toFind.has(trialPerm)) {
          sp += trialAdds[t];
          toFind.delete(trialPerm);
          found = true;
          break;
        }
      }
    }
  }
  check(sp, perms);
  return sp;
}

// Concatenate all perms, last to first, if not already part of the concatenation.
function sPerm1(n: i32): string {
  const perms = allPerms(n);
  let sp = "";
  for (let i = perms.length - 1; i >= 0; i--) {
    if (!sp.includes(perms[i])) sp += perms[i];
  }
  check(sp, perms);
  return sp;
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
function sPerm2(n: i32): string {
  const perms = allPerms(n);
  let sp = "";
  let lo: i32 = 0;
  let hi: i32 = perms.length - 1;
  while (lo <= hi) {
    let nxt = perms[lo++];
    if (!sp.includes(nxt)) sp += nxt;
    if (lo <= hi) {
      nxt = perms[hi--];
      if (!sp.includes(nxt)) sp += nxt;
    }
  }
  check(sp, perms);
  return sp;
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
function sPerm3(n: i32, sign: i32): string {
  const perms = allPerms(n);
  const taken = new Array<bool>(perms.length);
  let sp = "";
  for (let left = perms.length; left > 0; left--) {
    const lastN = sp.length < n ? sp : sp.substring(sp.length - n);
    const m: i32 = n < lastN.length ? n : lastN.length;
    let best: i32 = -1;
    let bestVal: i32 = -1000000;
    for (let i = 0; i < perms.length; i++) {
      if (taken[i]) continue;
      const p = perms[i];
      let score: i32 = 0;
      for (let j: i32 = 0; j < m; j++) {
        if (p.charCodeAt(j) == lastN.charCodeAt(j)) score++;
      }
      if (sign * score > bestVal) {
        bestVal = sign * score;
        best = i;
      }
    }
    taken[best] = true;
    if (!sp.includes(perms[best])) sp += perms[best];
  }
  check(sp, perms);
  return sp;
}

function runAlgo(a: i32, n: i32): string {
  if (a == 0) return sPerm0(n);
  if (a == 1) return sPerm1(n);
  if (a == 2) return sPerm2(n);
  if (a == 3) return sPerm3(n, 1);
  return sPerm3(n, -1);
}

// Fixed-point text with the given number of decimals (AssemblyScript has no toFixed).
function fixed(x: f64, decimals: i32): string {
  let scale: f64 = 1;
  for (let i = 0; i < decimals; i++) scale *= 10;
  const v: i64 = <i64>Math.round(x * scale);
  const whole: i64 = v / <i64>scale;
  let frac = (v % <i64>scale).toString();
  while (frac.length < decimals) frac = "0" + frac;
  return whole.toString() + "." + frac;
}

const names: Array<string> = ["s_perm0", "s_perm1", "s_perm2", "s_perm3_max", "s_perm3_min"];
const docs: Array<string> = [
  "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars",
  "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.",
  "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.",
  "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...",
  "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...",
];

const longest = new Array<i64>(MAXN + 1);
let fact: i64 = 1;
for (let n: i32 = 0; n <= MAXN; n++) {
  if (n > 0) fact *= n;
  longest[n] = fact * n;
}
const weight = new Array<f64>(5);

console.log("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
for (let a: i32 = 0; a < 5; a++) {
  console.log("\n###\n### " + names[a] + "\n###");
  console.log("\n" + docs[a] + "\n");
  weight[a] = 1.0;
  for (let n: i32 = 1; n <= MAXN; n++) {
    const len = <i64>runAlgo(a, n).length;
    const r = <f64>len / <f64>longest[n];
    const wt = r * r;
    console.log("  For N=" + n.toString() + ": SP length " + len.toString().padStart(5) + " Max: " + longest[n].toString().padStart(5) + " Weight: " + fixed(wt, 2).padStart(5));
    weight[a] *= wt;
  }
  weight[a] = 1.0 / Math.pow(weight[a], 1.0 / <f64>MAXN);
  console.log(" ".repeat(29) + " Overall Weight: " + fixed(weight[a], 2).padStart(5));
}

console.log("\n###\n### Algorithms ordered by shortest superpermutations first\n###");
const order = new Array<i32>(5);
for (let i: i32 = 0; i < 5; i++) order[i] = i;
for (let i: i32 = 1; i < 5; i++) {
  for (let j: i32 = i; j > 0 && weight[order[j]] > weight[order[j - 1]]; j--) {
    const t = order[j];
    order[j] = order[j - 1];
    order[j - 1] = t;
  }
}
for (let i: i32 = 0; i < 5; i++) {
  console.log(names[order[i]].padStart(12) + " (" + fixed(weight[order[i]], 3) + ")");
}
