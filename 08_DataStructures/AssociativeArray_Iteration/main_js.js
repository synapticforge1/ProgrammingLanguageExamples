// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var myhash = {}; //a new, empty object
myhash["hello"] = 13;
myhash.world = 31; //obj.name is equivalent to obj["name"] for certain values of name
myhash["!"] = 71;

//iterate using for..in loop
for (var key in myhash) {
  //ensure key is in object and not in prototype
  if (myhash.hasOwnProperty(key)) {
    console.log("key = " + key + ", value = " + myhash[key]);
  }
}

//iterate over the keys only
for (var key in myhash) {
  console.log("key = " + key);
}

//iterate using ES5.1 Object.keys() and Array.prototype.map()
var keys = Object.keys(myhash); //get Array of object keys (doesn't get prototype keys)
keys.map(function (key) {
  console.log("key = " + key);
});

//iterate over the values only
Object.values(myhash).forEach(function (value) {
  console.log("value = " + value);
});
