// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
Array.prototype.bubblesort = function () {
  var done = false;
  while (!done) {
    done = true;
    for (var i = 1; i < this.length; i++) {
      if (this[i - 1] > this[i]) {
        done = false;
        [this[i - 1], this[i]] = [this[i], this[i - 1]];
      }
    }
  }
  return this;
};

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
console.log(a.join(" "));
a.bubblesort();
console.log(a.join(" "));
