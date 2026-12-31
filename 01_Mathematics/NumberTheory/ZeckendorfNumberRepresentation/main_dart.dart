// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class Zeckendorf {
  static String getZeckendorf(int n) {
    if (n == 0) {
      return "0";
    }
    List<int> fibNumbers = [1];
    int nextFib = 2;
    while (nextFib <= n) {
      fibNumbers.add(nextFib);
      nextFib += fibNumbers[fibNumbers.length - 2];
    }
    StringBuffer sb = StringBuffer();
    for (int i = fibNumbers.length - 1; i >= 0; i--) {
      int fibNumber = fibNumbers[i];
      sb.write((fibNumber <= n) ? "1" : "0");
      if (fibNumber <= n) {
        n -= fibNumber;
      }
    }
    return sb.toString();
  }

  /// The distinct Fibonacci numbers from the first one >= n down to 1.
  static List<int> multipliers(int n) {
    List<int> fibNumbers = [1];
    int nextFib = 2;
    while (fibNumbers.last < n) {
      fibNumbers.add(nextFib);
      nextFib += fibNumbers[fibNumbers.length - 2];
    }
    return fibNumbers.reversed.toList();
  }

  static void main() {
    print("Fibonacci digit multipliers: ${multipliers(20)}");
    for (int i = 0; i <= 20; i++) {
      print("${i.toString().padLeft(3)}: ${getZeckendorf(i).padLeft(8)}");
    }
  }
}

void main() {
  Zeckendorf.main();
}
