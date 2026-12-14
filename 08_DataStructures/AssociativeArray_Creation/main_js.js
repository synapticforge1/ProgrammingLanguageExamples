// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A Map keeps insertion order and takes any value as key.
var olympicMedals = new Map();
olympicMedals.set("United States", { gold: 1072, silver: 859, bronze: 749 });
olympicMedals.set("Soviet Union", { gold: 473, silver: 376, bronze: 355 });
olympicMedals.set("Great Britain", { gold: 246, silver: 276, bronze: 284 });
olympicMedals.set("Germany", { gold: 252, silver: 260, bronze: 270 });

//iterating using ES6 for..of syntax
for (var country of olympicMedals.keys()) {
  var t = olympicMedals.get(country);
  console.log(country + ": Triple(gold=" + t.gold + ", silver=" + t.silver + ", bronze=" + t.bronze + ")");
}
