// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

const billion = 1000000000;

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
String oneDigitAtATime(int n) {
  final passes = n + 10;
  final rest = Int32List(passes * 10 ~/ 3 + 10)..fillRange(0, passes * 10 ~/ 3 + 10, 2);
  final digits = <int>[];
  for (var done = 0; done < passes; done++) {
    var carry = 0;
    for (var i = rest.length - 1; i > 0; i--) {
      final number = rest[i] * 10 + carry;
      final whole = number ~/ (2 * i + 1);
      rest[i] = number - whole * (2 * i + 1);
      carry = whole * i;
    }
    final number = rest[0] * 10 + carry;
    var digit = number ~/ 10;
    rest[0] = number % 10;
    // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
    if (digit == 10) {
      digit = 0;
      var last = done - 1;
      while (digits[last] == 9) {
        digits[last--] = 0;
      }
      digits[last]++;
    }
    digits.add(digit);
  }
  return digits.take(n).join();
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
String nineDigitsAtATime(int n) {
  final passes = (n + 7) ~/ 9 + 1;
  final rest = Uint32List(passes * 30 + 10)..fillRange(0, passes * 30 + 10, 2);
  final groups = <int>[];
  for (var done = 0; done < passes; done++) {
    var carry = 0;
    for (var i = (passes - done) * 30 + 9; i > 0; i--) {
      final number = rest[i] * billion + carry;
      final whole = number ~/ (2 * i + 1);
      rest[i] = number - whole * (2 * i + 1);
      carry = whole * i;
    }
    if (done == 0) {
      carry += 2 * billion; // the first group is 3141592653
    } else if (carry >= billion) {
      carry -= billion;
      var last = done - 1;
      while (groups[last] == billion - 1) {
        groups[last--] = 0;
      }
      groups[last]++;
    }
    groups.add(carry);
  }
  return groups.map((group) => '$group'.padLeft(9, '0')).join().substring(0, n);
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
final class Mpz extends Struct {
  @Int()
  external int allocated;
  @Int()
  external int size;
  external Pointer<Void> limbs;
}

typedef Number = Pointer<Mpz>;

// verify says where the library is; without it the system looks for it itself.
final gmp = DynamicLibrary.open(
  Platform.environment['EXAMPLE_LIBRARY'] ??
      (Platform.isWindows ? 'libgmp-10.dll' : Platform.isMacOS ? 'libgmp.dylib' : 'libgmp.so.10'),
);
final c = Platform.isWindows ? DynamicLibrary.open('msvcrt.dll') : DynamicLibrary.process();
final malloc = c.lookupFunction<Pointer<Void> Function(Size), Pointer<Void> Function(int)>('malloc');
final free = c.lookupFunction<Void Function(Pointer<Void>), void Function(Pointer<Void>)>('free');

typedef NativeThree = Void Function(Number, Number, Number);
typedef Three = void Function(Number, Number, Number);
final mpzInit = gmp.lookupFunction<Void Function(Number), void Function(Number)>('__gmpz_init', isLeaf: true);
final mpzClear = gmp.lookupFunction<Void Function(Number), void Function(Number)>('__gmpz_clear', isLeaf: true);
final mpzImport = gmp.lookupFunction<
  Void Function(Number, Size, Int, Size, Int, Size, Pointer<Uint64>),
  void Function(Number, int, int, int, int, int, Pointer<Uint64>)
>('__gmpz_import', isLeaf: true);
final mpzMul = gmp.lookupFunction<NativeThree, Three>('__gmpz_mul', isLeaf: true);
final mpzAddmul = gmp.lookupFunction<NativeThree, Three>('__gmpz_addmul', isLeaf: true);
final mpzSubmul = gmp.lookupFunction<NativeThree, Three>('__gmpz_submul', isLeaf: true);
final mpzTdivQ = gmp.lookupFunction<NativeThree, Three>('__gmpz_tdiv_q', isLeaf: true);
final mpzUiPowUi = gmp.lookupFunction<
  Void Function(Number, UnsignedLong, UnsignedLong),
  void Function(Number, int, int)
>('__gmpz_ui_pow_ui', isLeaf: true);
final mpzSqrt = gmp.lookupFunction<Void Function(Number, Number), void Function(Number, Number)>('__gmpz_sqrt', isLeaf: true);
final mpzGetStr = gmp.lookupFunction<
  Pointer<Void> Function(Pointer<Uint8>, Int, Number),
  Pointer<Void> Function(Pointer<Uint8>, int, Number)
>('__gmpz_get_str', isLeaf: true);

final word = malloc(8).cast<Uint64>();

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
void set(Number number, int value) {
  word.value = value;
  mpzImport(number, 1, -1, 8, 0, 0, word);
}

Number big(int value) {
  final number = malloc(sizeOf<Mpz>()).cast<Mpz>();
  mpzInit(number);
  set(number, value);
  return number;
}

void clear(List<Number> numbers) {
  for (final number in numbers) {
    mpzClear(number);
    free(number.cast());
  }
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
(Number, Number, Number) addTerms(int a, int b) {
  if (b - a <= 32) {
    final p = big(1), q = big(1), t = big(0), factor = big(0);
    for (var k = a; k < b; k++) {
      if (k > 0) {
        set(factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1));
        mpzMul(p, p, factor);
        set(factor, k * k * k);
        mpzMul(q, q, factor);
        mpzMul(t, t, factor);
        set(factor, 10939058860032000);
        mpzMul(q, q, factor);
        mpzMul(t, t, factor);
      }
      set(factor, 545140134 * k + 13591409);
      k.isOdd ? mpzSubmul(t, p, factor) : mpzAddmul(t, p, factor);
    }
    clear([factor]);
    return (p, q, t);
  }
  final middle = (a + b) ~/ 2;
  final (p, q, t) = addTerms(a, middle);
  final (p2, q2, t2) = addTerms(middle, b);
  mpzMul(t, t, q2);
  mpzAddmul(t, p, t2);
  mpzMul(p, p, p2);
  mpzMul(q, q, q2);
  clear([p2, q2, t2]);
  return (p, q, t);
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
String allAtOnce(int n) {
  final (p, q, t) = addTerms(0, n ~/ 14 + 2);
  final root = big(0), factor = big(10005);
  mpzUiPowUi(root, 10, 2 * n + 10);
  mpzMul(root, root, factor);
  mpzSqrt(root, root); // has 6 digits more than needed
  mpzMul(q, q, root);
  set(factor, 426880);
  mpzMul(q, q, factor);
  set(factor, 1000000);
  mpzMul(t, t, factor);
  mpzTdivQ(q, q, t);
  final text = malloc(n + 2).cast<Uint8>();
  mpzGetStr(text, 10, q);
  final digits = String.fromCharCodes(text.asTypedList(n));
  free(text.cast());
  clear([p, q, t, root, factor]);
  return digits;
}

void report(String name, int n, String Function(int) piDigits) {
  final clock = Stopwatch()..start();
  final digits = piDigits(n);
  final ms = clock.elapsedMicroseconds / 1000;
  final sum = digits.codeUnits.fold(0, (sum, digit) => sum + digit - 48);
  print('$name, $n digits: ends in ${digits.substring(n - 10)}, sum of the digits = $sum');
  stderr.writeln('$name, $n digits: ${ms.toStringAsFixed(3)} ms');
}

void main() {
  report('One digit at a time', 1000, oneDigitAtATime);
  report('Nine digits at a time', 1000, nineDigitsAtATime);
  report('All at once', 1000, allAtOnce);
  report('All at once', 10000, allAtOnce);
}
