// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for Bun (the removed sys module replaced by console.log). See ATTRIBUTION.md.
var fs = require('fs');
fs.readFile('./rsc/unixdict.txt', 'ascii', function (err, data) {
    var is_ordered = function(word){return word.split('').sort().join('') === word;},
        ordered_words = data.split(/\r?\n/).filter(is_ordered).sort(function(a, b){return a.length - b.length}).reverse(),
        longest = [], curr = len = ordered_words[0].length, lcv = 0;
    while (curr === len){
        longest.push(ordered_words[lcv]);
        curr = ordered_words[++lcv].length;
    };
    console.log(longest.sort().join('\n'));
});
