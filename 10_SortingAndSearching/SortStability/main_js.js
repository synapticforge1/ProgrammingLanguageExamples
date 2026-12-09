// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function show(title, rows) {
  console.log(title);
  for (const [country, city] of rows) console.log(country + " " + city);
}

var ary = [["UK", "London"], ["US", "New York"], ["US", "Birmingham"], ["UK", "Birmingham"]];
show("Original:", ary);
console.log("");

/* a stable sort will output ["US", "Birmingham"] before ["UK", "Birmingham"] */
var byCity = ary.slice();
byCity.sort(function(a,b){return (a[1]<b[1] ? -1 : (a[1]>b[1] ? 1 : 0))});
show("When sorted by city:", byCity);
console.log("");

var byCountry = ary.slice();
byCountry.sort(function(a,b){return (a[0]<b[0] ? -1 : (a[0]>b[0] ? 1 : 0))});
show("When sorted by country:", byCountry);
