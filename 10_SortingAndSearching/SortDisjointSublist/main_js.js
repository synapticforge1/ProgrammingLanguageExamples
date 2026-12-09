// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for modern JavaScript engines (sort comparators must return a number, not a boolean).
function sort_disjoint(values, indices) {
  var sublist = [];
  indices.sort(function(a, b) { return a - b; });

  for (var i = 0; i < indices.length; i += 1) {
    sublist.push(values[indices[i]]);
  }

  sublist.sort(function(a, b) { return b - a; });

  for (var i = 0; i < indices.length; i += 1) {
    values[indices[i]] = sublist.pop();
  }

  return values;
}

var d = sort_disjoint([7, 6, 5, 4, 3, 2, 1, 0], [6, 1, 7]);
console.log("[" + d.join(", ") + "]");
