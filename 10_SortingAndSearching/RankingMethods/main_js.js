// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const xs = 'Solomon Jason Errol Garry Bernard Barry Stephen'.split(' '),
    ns = [44, 42, 42, 41, 41, 41, 39];

// already best-first; a stable sort on score keeps the given order of ties
const sorted = xs.map((x, i) => ({
        name: x,
        score: ns[i]
    }))
    .sort((a, b) => b.score - a.score);

const names = sorted.map(x => x.name),
    scores = sorted.map(x => x.score),
    reversed = scores.slice(0)
    .reverse(),
    unique = scores.filter((x, i) => scores.indexOf(x) === i);

// RANKINGS AS FUNCTIONS OF SCORES: SORTED, REVERSED AND UNIQUE

// rankings :: Int -> Int -> Dictonary
const rankings = (score, index) => ({
    name: names[index],
    score,
    Ordinal: index + 1,
    Standard: scores.indexOf(score) + 1,
    Modified: reversed.length - reversed.indexOf(score),
    Dense: unique.indexOf(score) + 1,

    Fractional: (n => (
        (scores.indexOf(n) + 1) +
        (reversed.length - reversed.indexOf(n))
    ) / 2)(score)
});

const rows = scores.map(rankings);

console.log("\nScores to be ranked (best first):");
rows.forEach(x => console.log(`        ${x.score} ${x.name}`));

const show = (title, key, fmt) => {
    console.log(`\n${title}:`);
    rows.forEach(x => console.log(`  ${fmt(x[key])}, [${x.score}, '${x.name}']`));
};
const int3 = v => String(v).padStart(3);
show("scRank", "Standard", int3);
show("mcRank", "Modified", int3);
show("dRank", "Dense", int3);
show("oRank", "Ordinal", int3);
show("fRank", "Fractional", v => v.toFixed(1));
