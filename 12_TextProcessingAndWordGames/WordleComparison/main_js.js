// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
const wordleScore = (target, guess) => {
  const answerCopy = [...target];
  const g = [...guess];
  const result = g.map(() => 0);
  g.forEach((c, i) => {
    if (c === answerCopy[i]) {
      answerCopy[i] = null;
      result[i] = 2;
    }
  });
  g.forEach((c, i) => {
    if (result[i] === 2) return;
    const ix = answerCopy.indexOf(c);
    if (ix >= 0) {
      answerCopy[ix] = null;
      result[i] = 1;
    }
  });
  return result;
};

const wordleReport = (target, guess) => {
  const scoreNames = ["gray", "amber", "green"];
  if ([...target].length !== 5) return `${target}: Expected 5 character target.`;
  if ([...guess].length !== 5) return `${guess}: Expected 5 character guess.`;
  const scores = wordleScore(target, guess);
  return [target, guess, JSON.stringify(scores).replace(/,/g, ", "),
    scores.map((n) => scoreNames[n]).join(" ")].join(" -> ");
};

const pairs = [
  ["ALLOW", "LOLLY"], ["CHANT", "LATTE"], ["ROBIN", "ALERT"],
  ["ROBIN", "SONIC"], ["ROBIN", "ROBIN"], ["BULLY", "LOLLY"],
  ["ADAPT", "SÅLÅD"], ["Ukraine", "Ukraíne"], ["BBAAB", "BBBBBAA"],
  ["BBAABBB", "AABBBAA"],
];
console.log("Target -> Guess -> Scores\n");
console.log(pairs.map(([t, g]) => wordleReport(t, g)).join("\n"));
