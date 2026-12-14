// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// An element is either an integer or a string (the shared data mixes both).
struct Item {
  public bool is_str;
  public int n;
  public string s;
}

Item num(int n) {
  return Item() { is_str = false, n = n, s = "" };
}

Item str(string s) {
  return Item() { is_str = true, n = 0, s = s };
}

bool same(Item a, Item b) {
  if (a.is_str != b.is_str)
    return false;
  return a.is_str ? a.s == b.s : a.n == b.n;
}

bool elem(Item[] a, int n, Item e) {
  for (int i = 0; i < n; i++)
    if (same(a[i], e))
      return true;
  return false;
}

// Removes the duplicates in place, keeping the first occurrences; returns how many remain. O(n ^ 2).
int nub(Item[] a) {
  int m = 0;
  for (int i = 0; i < a.length; i++)
    if (!elem(a, m, a[i]))
      a[m++] = a[i];
  return m;
}

void main() {
  Item[] a = { num(1), num(2), num(3), str("a"), str("b"), str("c"),
               num(2), num(3), num(4), str("b"), str("c"), str("d") };
  int n = nub(a);

  var sb = new StringBuilder();
  sb.append("[");
  for (int i = 0; i < n; i++) {
    if (i > 0)
      sb.append(", ");
    if (a[i].is_str)
      sb.append("'" + a[i].s + "'");
    else
      sb.append(a[i].n.to_string());
  }
  sb.append("]");
  print("%s\n", sb.str);
}
