// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void gnomeSort(List<int> arr) {
  int ub = arr.length - 1;
  int i = 0 + 1;
  int j = 0 + 2;

  while (i <= ub) {
    if (arr[i - 1] <= arr[i]) {
      i = j;
      j++;
    } else {
      int temp = arr[i - 1];
      arr[i - 1] = arr[i];
      arr[i] = temp;
      i--;
      if (i == 0) {
        i = j;
        j++;
      }
    }
  }
}

void main() {
  List<int> array = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(array.join(' '));
  gnomeSort(array); // Sort the array
  print(array.join(' '));
}
