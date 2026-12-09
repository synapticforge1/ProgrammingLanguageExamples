// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for Bun (Node file reading replaces Windows Script Host ActiveX). See ATTRIBUTION.md.
var fs = require("fs");
var lines = fs.readFileSync("mlijobs.txt", "utf8").split("\n");
var in_use = 0, max_in_use = -1, max_in_use_at = [];

for (var i = 0; i < lines.length; i++) {
    var line = lines[i].replace(/\r$/, "");
    if (line.substr(8,3) == "OUT") {
        in_use++;
        if (in_use > max_in_use) {
            max_in_use = in_use;
            max_in_use_at = [ line.split(' ')[3] ];
        }
        else if (in_use == max_in_use)
            max_in_use_at.push( line.split(' ')[3] );
    }
    else if (line.substr(8,2) == "IN")
        in_use--;
}

console.log("Maximum simultaneous license use is " + max_in_use + " at the following times:\n  " + max_in_use_at.join('\n  '));
