// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void insertion_sort(int[] array) {
  for (int i = 1; i < array.length; i++) {
    var val = array[i];
    var j = i;
    while (j > 0 && val < array[j - 1]) {
      array[j] = array[j - 1];
      j--;
    }
    array[j] = val;
  }
}

void print_all(int[] array) {
  var sb = new StringBuilder();
  for (int i = 0; i < array.length; i++)
    sb.append_printf("%s%d", i == 0 ? "" : " ", array[i]);
  print("%s\n", sb.str);
}

void main() {
  int[] array = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  print_all(array);
  insertion_sort(array);
  print_all(array);
}
