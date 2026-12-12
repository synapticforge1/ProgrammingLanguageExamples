// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Code points of a string (an array, so a character outside the BMP counts as one).
function codePoints(s: string): Array<i32> {
  const out = new Array<i32>();
  let i = 0;
  while (i < s.length) {
    const c = s.codePointAt(i);
    out.push(c);
    i += c > 0xffff ? 2 : 1;
  }
  return out;
}

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
function wordle(answer: Array<i32>, guess: Array<i32>): Array<i32> {
  const n = guess.length;
  const answerCopy = answer.slice(0);
  const result = new Array<i32>(n).fill(0);
  for (let i = 0; i < n; i++) {
    if (guess[i] == answerCopy[i]) {
      answerCopy[i] = 0;
      result[i] = 2;
    }
  }
  for (let i = 0; i < n; i++) {
    if (result[i] == 2) continue;
    for (let j = 0; j < n; j++) {
      if (answerCopy[j] == guess[i]) {
        answerCopy[j] = 0;
        result[i] = 1;
        break;
      }
    }
  }
  return result;
}

const names: Array<string> = ["gray", "amber", "green"];
const targets: Array<string> = ["ALLOW", "CHANT", "ROBIN", "ROBIN", "ROBIN", "BULLY", "ADAPT", "Ukraine", "BBAAB", "BBAABBB"];
const guesses: Array<string> = ["LOLLY", "LATTE", "ALERT", "SONIC", "ROBIN", "LOLLY", "S\u00C5L\u00C5D", "Ukra\u00EDne", "BBBBBAA", "AABBBAA"];

console.log("Target -> Guess -> Scores\n");
for (let p = 0; p < targets.length; p++) {
  const target = targets[p];
  const guess = guesses[p];
  const a = codePoints(target);
  const g = codePoints(guess);
  if (a.length != 5) {
    console.log(target + ": Expected 5 character target.");
  } else if (g.length != 5) {
    console.log(guess + ": Expected 5 character guess.");
  } else {
    const res = wordle(a, g);
    let nums = "";
    let words = "";
    for (let i = 0; i < res.length; i++) {
      if (i > 0) {
        nums += ", ";
        words += " ";
      }
      nums += res[i].toString();
      words += names[res[i]];
    }
    console.log(target + " -> " + guess + " -> [" + nums + "] -> " + words);
  }
}
