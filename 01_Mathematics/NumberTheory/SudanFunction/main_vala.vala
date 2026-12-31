// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int F(int n, int x, int y) {
  if (n == 0) {
    return x + y;
  } else if (y == 0) {
    return x;
  }
  return F(n - 1, F(n, x, y - 1), F(n, x, y - 1) + y);
}

void main() {
  print("F(1,3,3) =  %d\n", F(1, 3, 3));
}
