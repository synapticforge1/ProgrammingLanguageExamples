// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), with print replaced by console.log. See ATTRIBUTION.md.
function printAll() {
  for (var i=0; i<arguments.length; i++)
    console.log(arguments[i])
}
printAll("Mary", "had", "a", "little", "lamb");
var args = ["Rosetta", "Code", "Is", "Awesome!"]
printAll.apply(null, args)
