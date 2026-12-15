// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (both results are printed; stripCtl is added for the controls-only line). See ATTRIBUTION.md.
const test = "\ba\x00b\n\rc\fd\xc3";

// s -> s (extended characters kept)
function stripCtl(s) {
    return s.split("").filter(function (x) {
        var n = x.charCodeAt(0);

        return 31 < n && 127 != n;
    }).join("");
}

console.log(stripCtl(test));
console.log((function (strTest) {

    // s -> s
    function strip(s) {
        return s.split('').filter(function (x) {
            var n = x.charCodeAt(0);

            return 31 < n && 127 > n;
        }).join('');
    }

    return strip(strTest);

})(test));
