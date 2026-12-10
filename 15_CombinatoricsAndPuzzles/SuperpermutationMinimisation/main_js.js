// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code JavaScript solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
const MAXN = 7;

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
function permutations(s) {
  const out = [];
  const used = new Array(s.length).fill(false);
  let cur = "";
  (function rec() {
    if (cur.length === s.length) { out.push(cur); return; }
    for (let i = 0; i < s.length; i++) {
      if (used[i]) continue;
      used[i] = true;
      cur += s[i];
      rec();
      cur = cur.slice(0, -1);
      used[i] = false;
    }
  })();
  return out;
}

const allChars = (n) => "ABCDEFGHIJKLMNOPQRSTUVWXYZ".slice(0, n);

function check(sp, allperms) {
  for (const p of allperms) if (!sp.includes(p)) throw new Error("Not every permutation is in the superpermutation");
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
function sPerm0(n) {
  const allperms = permutations(allChars(n));
  let sp = allperms[0];
  const tofind = new Set(allperms.slice(1));
  while (tofind.size > 0) {
    let done = false;
    for (let skip = 1; skip < n && !done; skip++) {
      const tail = sp.slice(sp.length - n).slice(0, skip);
      for (const trialAdd of permutations(tail)) {
        const trialPerm = (sp + trialAdd).slice(sp.length + trialAdd.length - n);
        if (tofind.has(trialPerm)) {
          sp += trialAdd;
          tofind.delete(trialPerm);
          done = true;
          break;
        }
      }
    }
    if (!done) throw new Error("no progress");
  }
  check(sp, allperms);
  return sp;
}

// Concatenate all perms, last to first, if not already part of the concatenation.
function sPerm1(n) {
  const allperms = permutations(allChars(n)).sort();
  let sp = "";
  for (let i = allperms.length - 1; i >= 0; i--) if (!sp.includes(allperms[i])) sp += allperms[i];
  check(sp, allperms);
  return sp;
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
function sPerm2(n) {
  const allperms = permutations(allChars(n)).sort();
  let sp = "";
  let lo = 0, hi = allperms.length; // perms[lo, hi) remain
  while (lo < hi) {
    const a = allperms[lo++];
    if (!sp.includes(a)) sp += a;
    if (lo < hi) {
      const b = allperms[--hi];
      if (!sp.includes(b)) sp += b;
    }
  }
  check(sp, allperms);
  return sp;
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
function sPerm3(n, sign) {
  const allperms = permutations(allChars(n)).sort();
  const perms = [...allperms];
  let sp = "";
  while (perms.length > 0) {
    const lastn = sp.length < n ? sp : sp.slice(sp.length - n);
    let best = 0, bestVal = -Infinity;
    for (let i = 0; i < perms.length; i++) {
      const p = perms[i];
      let score = 0;
      for (let j = 0; j < p.length && j < lastn.length; j++) if (p[j] === lastn[j]) score++;
      if (sign * score > bestVal) { bestVal = sign * score; best = i; }
    }
    const nxt = perms.splice(best, 1)[0];
    if (!sp.includes(nxt)) sp += nxt;
  }
  check(sp, allperms);
  return sp;
}

const algos = [
  ["s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", sPerm0],
  ["s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", sPerm1],
  ["s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", sPerm2],
  ["s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", (n) => sPerm3(n, 1)],
  ["s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", (n) => sPerm3(n, -1)],
];
const longest = [];
let f = 1;
for (let n = 0; n <= MAXN; n++) {
  if (n > 0) f *= n;
  longest.push(f * n);
}

console.log("Generate a short Superpermutation of n characters A... as a string using various algorithms.");
const weights = [];
for (const [name, doc, func] of algos) {
  console.log(`\n###\n### ${name}\n###`);
  console.log(`\n${doc}\n`);
  let weight = 1.0;
  for (let n = 1; n <= MAXN; n++) {
    const len = func(n).length;
    const r = len / longest[n];
    const wt = r * r;
    console.log(`  For N=${n}: SP length ${String(len).padStart(5)} Max: ${String(longest[n]).padStart(5)} Weight: ${wt.toFixed(2).padStart(5)}`);
    weight *= wt;
  }
  weight = 1 / Math.pow(weight, 1 / MAXN);
  console.log(`${" ".repeat(29)} Overall Weight: ${weight.toFixed(2).padStart(5)}`);
  weights.push([name, weight]);
}

console.log("\n###\n### Algorithms ordered by shortest superpermutations first\n###");
weights.sort((a, b) => b[1] - a[1]);
for (const [name, w] of weights) console.log(`${name.padStart(12)} (${w.toFixed(3)})`);
