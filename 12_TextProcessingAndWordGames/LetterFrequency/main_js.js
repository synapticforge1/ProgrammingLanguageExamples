// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const fs = require('fs');

(function(txt) {

    var cs = txt.toLowerCase().split(''),
        i = cs.length,
        dct =  {},
        c = '',
        keys;

    while (i--) {
        c = cs[i];
        dct[c] = (dct[c] || 0) + 1;
    }

    keys = Object.keys(dct).filter(function (k) { return k >= 'a' && k <= 'z'; });
    keys.sort();
    keys.forEach(function (c) { console.log(c + '=' + dct[c]); });

})(fs.readFileSync('rsc/unixdict.txt', 'utf8'));
