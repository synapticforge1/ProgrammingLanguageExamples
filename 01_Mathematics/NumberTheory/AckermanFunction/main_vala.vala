// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code Vala solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
uint64 ackermann(uint64 m, uint64 n) {
  if (m == 0) return n + 1;
  if (n == 0) return ackermann(m - 1, 1);
  return ackermann(m - 1, ackermann(m, n - 1));
}

void main () {
  for (uint64 m = 0; m <= 4; ++m) {
    for (uint64 n = 0; n < 5 - m; ++n) {
      print(@"A($m, $n) = $(ackermann(m,n))\n");
    }
  }
}
