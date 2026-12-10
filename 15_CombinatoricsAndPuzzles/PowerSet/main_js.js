// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function repr(a) {
    return JSON.stringify(a).replace(/,/g, ", ");
}

function powerset(ary) {
    var ps = [[]];
    for (var i = 0; i < ary.length; i++) {
        console.log("r: " + repr(ps).padEnd(55) + " e: " + ary[i]);
        for (var j = 0, len = ps.length; j < len; j++) {
            ps.push(ps[j].concat(ary[i]));
        }
    }
    return ps;
}

var s = [0, 1, 2, 3];
var res = powerset(s);
console.log("\npowersetlist(" + repr(s) + ") =\n  " + repr(res));
