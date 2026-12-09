// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function binary_search_recursive(a, value, lo, hi) {
  if (hi < lo) { return null; }

  var mid = Math.floor((lo + hi) / 2);

  if (a[mid] > value) {
    return binary_search_recursive(a, value, lo, mid - 1);
  }
  if (a[mid] < value) {
    return binary_search_recursive(a, value, mid + 1, hi);
  }
  return mid;
}

function binary_search_iterative(a, value) {
  var mid, lo = 0,
      hi = a.length - 1;

  while (lo <= hi) {
    mid = Math.floor((lo + hi) / 2);

    if (a[mid] > value) {
      hi = mid - 1;
    } else if (a[mid] < value) {
      lo = mid + 1;
    } else {
      return mid;
    }
  }
  return null;
}

function report(x, i) {
  console.log(i !== null ? `${x} is at index ${i}.` : `${x} is not found.`);
}

var a = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782];
report(2, binary_search_iterative(a, 2));
report(782, binary_search_iterative(a, 782));
report(5, binary_search_recursive(a, 5, 0, a.length - 1));
report(-31, binary_search_recursive(a, -31, 0, a.length - 1));
