// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
interface Triple {
    gold: number;
    silver: number;
    bronze: number;
}

(function main() {
    const olympicMedals: { [key: string]: Triple } = {
        "United States": { gold: 1072, silver: 859, bronze: 749 },
        "Soviet Union": { gold: 473, silver: 376, bronze: 355 },
        "Great Britain": { gold: 246, silver: 276, bronze: 284 },
        "Germany": { gold: 252, silver: 260, bronze: 270 }
    };

    for (const [country, medals] of Object.entries(olympicMedals)) {
        console.log(`${country}: Triple(gold=${medals.gold}, silver=${medals.silver}, bronze=${medals.bronze})`);
    }
})();
