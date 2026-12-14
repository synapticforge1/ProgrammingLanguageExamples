// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var width = 5;   // read with prompt() on the RC page
var height = 4;

//make 2D array
var arr = new Array(height);

for (var i = 0; i < height; i++) {
  arr[i] = new Array(width);
}

//set value of elements
for (var i = 0; i < height; i++) {
  for (var j = 0; j < width; j++) {
    arr[i][j] = 1 + i + j;
  }
}
//print values
for (var i = 0; i < height; i++) {
  console.log('[ ' + arr[i].join(', ') + ' ]');
}

//cleanup array
arr = void(0);
