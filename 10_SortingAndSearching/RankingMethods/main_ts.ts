// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Ranking functions corrected during the conversion (user-approved).
// main.ts
type ScoreEntry = [number, string];

class RankingMethods {
  // Standard Competition Ranking (1224)
  static *scRank(iterable: ScoreEntry[], start: number): Generator<[number, ScoreEntry]> {
    let lastResult: number | null = null;
    let lastRank = start;
    for (let i = 0; i < iterable.length; i++) {
      const item = iterable[i];
      if (item[0] !== lastResult) {
        lastRank = i + start;
      }
      lastResult = item[0];
      yield [lastRank, item];
    }
  }

  // Modified Competition Ranking (1334)
  static *mcRank(iterable: ScoreEntry[], start: number): Generator<[number, ScoreEntry]> {
    let n = 0;
    while (n < iterable.length) {
      let end = n;
      while (end + 1 < iterable.length && iterable[end + 1][0] === iterable[n][0]) end++;
      for (let k = n; k <= end; k++) yield [end + start, iterable[k]];
      n = end + 1;
    }
  }

  // Dense Ranking (1223)
  static *dRank(iterable: ScoreEntry[], start: number): Generator<[number, ScoreEntry]> {
    let lastResult: number | null = null;
    let lastRank = start - 1;
    for (const item of iterable) {
      if (item[0] !== lastResult) {
        lastResult = item[0];
        lastRank++;
      }
      yield [lastRank, item];
    }
  }

  // Ordinal Ranking (1234)
  static *oRank(iterable: ScoreEntry[], start: number): Generator<[number, ScoreEntry]> {
    for (let i = 0; i < iterable.length; i++) {
      yield [i + start, iterable[i]];
    }
  }

  // Fractional Ranking (1, 2.5, 2.5, 4)
  static *fRank(iterable: ScoreEntry[], start: number): Generator<[number, ScoreEntry]> {
    let n = 0;
    while (n < iterable.length) {
      let end = n;
      while (end + 1 < iterable.length && iterable[end + 1][0] === iterable[n][0]) end++;
      const mean = (n + end) / 2 + start;
      for (let k = n; k <= end; k++) yield [mean, iterable[k]];
      n = end + 1;
    }
  }

  static main() {
    const scores: ScoreEntry[] = [
      [44, "Solomon"], [42, "Jason"], [42, "Errol"], 
      [41, "Garry"], [41, "Bernard"], [41, "Barry"], [39, "Stephen"]
    ];

    console.log("\nScores to be ranked (best first):");
    scores.forEach(s => console.log(`        ${s[0]} ${s[1]}`));

    const rankers = [this.scRank, this.mcRank, this.dRank, this.oRank, this.fRank];
    const names = ["scRank", "mcRank", "dRank", "oRank", "fRank"];

    names.forEach((name, i) => {
      console.log(`\n${name}:`);
      for (const [rank, entry] of rankers[i](scores, 1)) {
        const rankStr = name === "fRank" ? rank.toFixed(1).padStart(3) : rank.toString().padStart(3);
        console.log(`  ${rankStr}, [${entry[0]}, '${entry[1]}']`);
      }
    });
  }
}

RankingMethods.main();