// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool isPrime(int n) {
  if (n < 2) return false;
  if (n % 2 == 0) return n == 2;
  if (n % 3 == 0) return n == 3;
  int d = 5;
  while (d * d <= n) {
    if (n % d == 0) return false;
    d += 2;
    if (n % d == 0) return false;
    d += 4;
  }
  return true;
}

List<int> eligibleDivisors(int n) {
  if (n < 1) {
    return [];
  }
  int k = n % 2 == 0 ? 1 : 2;
  List<int> divs = [];
  for (int i = k + 1; i * i <= n; i += k) {
    if (n % i == 0) {
      divs.add(i);
      int j = n ~/ i;
      if (j != i) divs.add(j);
    }
  }
  if (divs.length > 1) {
    divs.sort();
  }
  return divs;
}

void main() {
  const int limit = 1000;
  print("Calmo numbers under 1,000:");
  print("Number  Eligible divisors           Partial sums");
  print("------------------------------------------------");

  for (int i = 2; i < limit; ++i) {
    List<int> ed = eligibleDivisors(i);
    int edc = ed.length;
    if (edc == 0 || edc % 3 != 0) continue;
    bool isCalmo = true;
    List<int> ps = [];
    for (int j = 0; j < edc; j += 3) {
      int sum = ed[j] + ed[j + 1] + ed[j + 2];
      if (!isPrime(sum)) {
        isCalmo = false;
        break;
      }
      ps.add(sum);
    }
    if (isCalmo) {
      String edStr = ed.join(', ');
      String psStr = ps.join(', ');
      print("${i.toString().padLeft(3)}     [$edStr]  \t[$psStr]");
    }
  }
}
