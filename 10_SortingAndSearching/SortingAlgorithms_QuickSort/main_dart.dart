// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Adapted from the Rosetta Code Dart solution (GFDL 1.3), updated for Dart 3 (no `var` on closure parameters, untyped List for the dynamic result). See ATTRIBUTION.md.
quickSort(List a) {
  if (a.length <= 1) {
    return a;
  }
  
  var pivot = a[0];
  var less = [];
  var more = [];
  var pivotList = [];
  
  // Partition
  a.forEach((i){    
    if (i.compareTo(pivot) < 0) {
      less.add(i);
    } else if (i.compareTo(pivot) > 0) {
      more.add(i);
    } else {
      pivotList.add(i);
    }
  });
  
  // Recursively sort sublists
  less = quickSort(less);
  more = quickSort(more);
  
  // Concatenate results
  less.addAll(pivotList);
  less.addAll(more);
  return less;
}

void main() {
  List arr = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(arr.join(' '));
  arr = quickSort(arr);
  print(arr.join(' '));
}
