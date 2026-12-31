// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart ints are 64 bits wide, so every value is masked to 32 bits.
const int mask = 0xFFFFFFFF;

String bits(int x) => (x & mask).toRadixString(2).padLeft(32, '0');

void main() {
  for (final n in [0, 1, -1, 42, -42, 2147483647, -2147483648]) {
    final plusOne = (~n + 1) & mask;
    final result = plusOne >= 0x80000000 ? plusOne - 0x100000000 : plusOne;
    print('n=$n bits=${bits(n)} flipped=${bits(~n)} plus_one=${bits(plusOne)} result=$result');
  }
}
