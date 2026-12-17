// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
int F(int n) { 
  if (n == 0) return 1;
  return n - M(F(n - 1));
}

int M(int n) { 
  if (n == 0) return 0;
  return n - F(M(n - 1));
}

void main() {
  print("[");
  for (int s = 0; s < 20; s++){
    print(s > 0 ? ", %d" : "%d", F(s));
  }
  print("]\n[");
  for (int s = 0; s < 20; s++){
    print(s > 0 ? ", %d" : "%d", M(s));
  }
  print("]\n");
}
