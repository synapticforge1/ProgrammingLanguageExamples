// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
Array.prototype.unique = function() {
    return [... new Set(this)]
}

var uniq = [1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d"].unique();
console.log("[" + uniq.map(function (x) { return typeof x === "string" ? "'" + x + "'" : String(x); }).join(", ") + "]");
