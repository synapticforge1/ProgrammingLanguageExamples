// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Based on the Rosetta Code JavaScript solution (GFDL 1.3) (typeof ... === "undefined" and delete), adapted to the shared test data. See ATTRIBUTION.md.
// A property that was never set, or was deleted, reads as undefined.
var obj = {}; // Empty object.

function check(which) {
  if (typeof (obj.name) === "undefined")
    console.log("name is undefined at " + which + " check");
}

check("first");
obj.name = "Chocolate";
check("second");
delete obj.name;
check("third");
obj.name = 42;
check("fourth");
console.log("Done");
