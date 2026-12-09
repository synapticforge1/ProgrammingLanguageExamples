// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void swap(int[] array, int i1, int i2) {
  if (array[i1] == array[i2])
    return;
  var tmp = array[i1];
  array[i1] = array[i2];
  array[i2] = tmp;
}

void cocktail_sort(int[] array) {
  while(true) {
    bool flag = false;
    int[] start = {1, array.length - 1};
    int[] end = {array.length, 0};
    int[] inc = {1, -1};
    for (int it = 0; it < 2; ++it) {
      flag = true;
      for (int i = start[it]; i != end[it]; i += inc[it])
	if (array[i - 1] > array[i]) {
	  swap(array, i - 1, i);
          flag = false;
	}
    }
    if (flag) return;
  }
}

void sort_array(int[] a) {
  cocktail_sort(a);
}

string show(int[] a) {
    var sb = new StringBuilder();
    for (int i = 0; i < a.length; i++) {
        if (i > 0) sb.append(" ");
        sb.append(a[i].to_string());
    }
    return sb.str;
}

void main() {
    int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
    print("%s\n", show(a));
    sort_array(a);
    print("%s\n", show(a));
}
