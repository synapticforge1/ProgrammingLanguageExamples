// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Triple {
  constructor(
    public gold: i32,
    public silver: i32,
    public bronze: i32
  ) {}
}

const olympicMedals = new Map<string, Triple>();
olympicMedals.set("United States", new Triple(1072, 859, 749));
olympicMedals.set("Soviet Union", new Triple(473, 376, 355));
olympicMedals.set("Great Britain", new Triple(246, 276, 284));
olympicMedals.set("Germany", new Triple(252, 260, 270));

// Print in the insertion order.
const order: Array<string> = ["United States", "Soviet Union", "Great Britain", "Germany"];
for (let i = 0; i < order.length; i++) {
  const country = order[i];
  if (olympicMedals.has(country)) {
    const t = olympicMedals.get(country);
    console.log(
      country + ": Triple(gold=" + t.gold.toString() + ", silver=" + t.silver.toString() +
      ", bronze=" + t.bronze.toString() + ")"
    );
  }
}
