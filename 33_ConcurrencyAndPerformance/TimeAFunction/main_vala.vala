// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const int REPS = 10000;

void nothing() {}

int identity(int x) {
  return x;
}

int[] quicksort(int[] l) {
  if (l.length <= 1) {
    return l;
  }
  int[] lt = {};
  int[] ge = {};
  for (int i = 1; i < l.length; i++) {
    if (l[i] < l[0]) {
      lt += l[i];
    } else {
      ge += l[i];
    }
  }
  int[] result = quicksort(lt);
  result += l[0];
  foreach (int v in quicksort(ge)) {
    result += v;
  }
  return result;
}

int[] range(int n) {
  int[] v = {};
  for (int i = 0; i < n; i++) {
    v += i;
  }
  return v;
}

string show(int[] v) {
  var sb = new StringBuilder("[");
  for (int i = 0; i < v.length; i++) {
    if (i > 0) {
      sb.append(", ");
    }
    sb.append(v[i].to_string());
  }
  sb.append("]");
  return sb.str;
}

// microseconds per call of f, measured with the monotonic clock
delegate long Action();

double usec(Action f) {
  long sink = 0;
  int64 start = GLib.get_monotonic_time();
  for (int r = 0; r < REPS; r++) {
    sink += f();
  }
  int64 end = GLib.get_monotonic_time();
  if (sink == -1) {
    print("%ld\n", sink);
  }
  return (double) (end - start) / REPS;
}

void report(string label, Action f) {
  stderr.printf("%s takes %f microseconds per call\n", label, usec(f));
}

void main() {
  print("nothing() -> none\n");
  report("nothing()", () => { nothing(); return 0; });
  print("identity(1) -> %d\n", identity(1));
  report("identity(1)", () => identity(1));
  print("pow(2, 30) -> %.0f\n", Math.pow(2.0, 30.0));
  report("pow(2, 30)", () => (long) Math.pow(2.0, 30.0));
  for (int n = 0; n < 10; n++) {
    print("qsort(range(%d)) -> %s\n", n, show(quicksort(range(n))));
    int len = n;
    report("qsort(range(%d))".printf(n), () => quicksort(range(len)).length);
  }
}
