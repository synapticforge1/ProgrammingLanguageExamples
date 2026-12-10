// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var fs = require('fs');
var words = fs.readFileSync('rsc/unixdict.txt', 'UTF-8').split('\n');

var i, item, max = 0,
    anagrams = new Map();   // a Map keeps first-seen key order

for (i = 0; i < words.length; i += 1) {
  if (words[i] === '') continue;
  var key = words[i].split('').sort().join('');
  if (!anagrams.has(key)) {
      anagrams.set(key, []);
  }
  var count = anagrams.get(key).push(words[i]); //push returns new array length
  max = Math.max(count, max);
}

//note, this returns all arrays that match the maximum length
for (item of anagrams.values()) {
    if (item.length === max) {
        console.log("[" + item.map(function (w) { return "'" + w + "'"; }).join(', ') + "]");
    }
}
