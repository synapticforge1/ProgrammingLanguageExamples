// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Park-Miller "minstd" generator, the same in every language: state starts at 1.
uint64 state = 1;

int irand(int n) {
  state = state * 48271 % 2147483647;
  return (int) (state % n);
}

int one_of_n(int n) {
  int r = 0;
  for (int i = 1; i < n; i++) {
    if (irand(i + 1) == 0) r = i;
  }
  return r;
}

void main() {
  int[] bins = new int[10];
  for (int t = 0; t < 1000000; t++) {
    int r = one_of_n(10);  // not bins[one_of_n(10)]++: valac evaluates that index twice
    bins[r]++;
  }
  var sb = new StringBuilder();
  sb.append("[");
  for (int i = 0; i < 10; i++) {
    sb.append_printf("%s%d", i == 0 ? "" : ", ", bins[i]);
  }
  sb.append("]");
  print("%s\n", sb.str);
}
