// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3): the RC nsort/e() key function is kept, with a global digit-padding regex, code-unit comparison instead of localeCompare (ICU orders '-' before '+'), and pre-transforms for features 6-9, which the RC code lacks. See ATTRIBUTION.md.

// RC nsort: key = collapse whitespace, lower-case, zero-pad digit runs to 20 digits
var nsort = function(input, pre) {
  var e = function(s) {
    return (' ' + pre(s) + ' ').replace(/[\s]+/g, ' ').toLowerCase().replace(/[\d]+/g, function(d) {
      d = '' + 1e20 + d;
      return d.substring(d.length - 20);
    });
  };
  return input.sort(function(a, b) {
    var ea = e(a), eb = e(b);
    return ea < eb ? -1 : ea > eb ? 1 : 0;
  });
};

// features 6-9 (not in the RC JavaScript code)
var identity = function(s) { return s; };
var title = function(s) {
  var m = /^(the|an|a) /i.exec(s);
  return m ? s.slice(m[0].length) : s;
};
var accents = function(s) {
  var from = "ÀÁÂÃÄÅÇÈÉÊËÌÍÎÏÑÒÓÔÕÖØÙÚÛÜÝŸàáâãäåçèéêëìíîïñòóôõöøùúûüýÿ";
  var to = "AAAAAACEEEEIIIINOOOOOOUUUUYYaaaaaaceeeeiiiinoooooouuuuyy";
  return s.replace(/[^\x00-\x7f]/g, function(c) { var i = from.indexOf(c); return i < 0 ? c : to[i]; });
};
var ligatures = function(s) {
  var map = { "Æ": "AE", "Ĳ": "IJ", "Œ": "OE", "æ": "ae", "ĳ": "ij", "œ": "oe" };
  return s.replace(/[ÆĲŒæĳœ]/g, function(c) { return map[c]; });
};
var replacements = function(s) {
  var map = { "ß": "ss", "ſ": "s", "ʒ": "s" };
  return s.replace(/[ßſʒ]/g, function(c) { return map[c]; });
};

// show whitespace controls as escapes
var display = function(s) {
  return s.replace(/[\t\n\v\f\r]/g, function(c) {
    return { "\t": "\\t", "\n": "\\n", "\v": "\\u000b", "\f": "\\u000c", "\r": "\\r" }[c];
  });
};

var lists = [
  [["ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"], identity],
  [["ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"], identity],
  [["Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\fspaces: 3-1", "Equiv.\vspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"], identity],
  [["cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"], identity],
  [["foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"], identity],
  [["The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda"], title],
  [["Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"], accents],
  [["Ĳ ligatured ij", "no ligature"], ligatures],
  [["Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1"], replacements],
];

console.log("The 9 string lists, sorted 'naturally':\n");
lists.forEach(function(item, i) {
  if (i > 0) console.log("");
  nsort(item[0], item[1]).forEach(function(s) {
    console.log("'" + (i === 2 ? display(s) : s) + "'");
  });
});
