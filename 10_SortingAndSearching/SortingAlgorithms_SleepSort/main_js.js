// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (50 ms per unit, Bun). See ATTRIBUTION.md.
Array.prototype.sleepSort = function (callback) {
  const res = [];
  for (let n of this)
    setTimeout(() => {
      res.push(n);
      if (this.length === res.length)
        callback(res);
    }, n * 50);
  return res;
};

const a = [3, 1, 4, 1, 5, 9, 2, 6];
console.log(a.join(" "));
a.sleepSort((res) => console.log(res.join(" ")));
