// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One thread per value: sleep value*50 ms, then append the value to the shared list.
Mutex mu;
int[] woke;
int nwoke = 0;

void sleep_sort(int[] a) {
  woke = new int[a.length];
  nwoke = 0;
  Thread<int>[] threads = new Thread<int>[a.length];
  for (int i = 0; i < a.length; i++) {
    int v = a[i];
    threads[i] = new Thread<int>(null, () => {
      Thread.usleep(v * 50 * 1000);
      mu.lock();
      woke[nwoke++] = v;
      mu.unlock();
      return 0;
    });
  }
  for (int i = 0; i < a.length; i++) threads[i].join();
  for (int i = 0; i < a.length; i++) a[i] = woke[i];
}

void print_all(int[] array) {
  var sb = new StringBuilder();
  for (int i = 0; i < array.length; i++)
    sb.append_printf("%s%d", i == 0 ? "" : " ", array[i]);
  print("%s\n", sb.str);
}

void main() {
  int[] a = {3, 1, 4, 1, 5, 9, 2, 6};
  print_all(a);
  sleep_sort(a);
  print_all(a);
}
