// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
// BigInt has no square root, so this program finds sqrt(10005) in another way; see allAtOnce.
const BILLION = 1_000_000_000;

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
function oneDigitAtATime(n: number): string {
  const passes = n + 10;
  const rest = new Int32Array(Math.floor((passes * 10) / 3) + 10).fill(2);
  const digits: number[] = [];
  for (let done = 0; done < passes; done++) {
    let carry = 0;
    for (let i = rest.length - 1; i > 0; i--) {
      const number = rest[i] * 10 + carry;
      const whole = (number / (2 * i + 1)) | 0;
      rest[i] = number - whole * (2 * i + 1);
      carry = whole * i;
    }
    const number = rest[0] * 10 + carry;
    let digit = Math.floor(number / 10);
    rest[0] = number % 10;
    // A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
    if (digit === 10) {
      digit = 0;
      let last = done - 1;
      while (digits[last] === 9) digits[last--] = 0;
      digits[last]++;
    }
    digits.push(digit);
  }
  return digits.slice(0, n).join("");
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
function nineDigitsAtATime(n: number): string {
  const passes = Math.floor((n + 7) / 9) + 1;
  const rest = new Uint32Array(passes * 30 + 10).fill(2);
  const groups: number[] = [];
  for (let done = 0; done < passes; done++) {
    // All numbers stay below 2 ** 53, up to which a number holds every whole number exactly.
    let carry = 0;
    for (let i = (passes - done) * 30 + 9; i > 0; i--) {
      const number = rest[i] * BILLION + carry;
      const whole = Math.floor(number / (2 * i + 1));
      rest[i] = number - whole * (2 * i + 1);
      carry = whole * i;
    }
    if (done === 0) {
      carry += 2 * BILLION; // the first group is 3141592653
    } else if (carry >= BILLION) {
      carry -= BILLION;
      let last = done - 1;
      while (groups[last] === BILLION - 1) groups[last--] = 0;
      groups[last]++;
    }
    groups.push(carry);
  }
  return groups.map((group) => String(group).padStart(9, "0")).join("").slice(0, n);
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
function addTerms(a: number, b: number): [p: bigint, q: bigint, t: bigint] {
  if (b - a <= 8) {
    let p = 1n, q = 1n, t = 0n;
    for (let k = a; k < b; k++) {
      if (k > 0) {
        p *= BigInt((6 * k - 5) * (2 * k - 1) * (6 * k - 1));
        const factor = BigInt(k * k * k) * 10939058860032000n;
        q *= factor;
        t *= factor;
      }
      const term = p * BigInt(545140134 * k + 13591409);
      t = k % 2 ? t - term : t + term;
    }
    return [p, q, t];
  }
  const middle = (a + b) >> 1;
  const [p1, q1, t1] = addTerms(a, middle);
  const [p2, q2, t2] = addTerms(middle, b);
  return [p1 * p2, q1 * q2, t1 * q2 + p1 * t2];
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum. The fraction x / y is very close to
// sqrt(10005) when x * x - 10005 * y * y = 1, as for 4001 / 40. Each step doubles the number of correct digits.
function allAtOnce(n: number): string {
  const [, q, t] = addTerms(0, Math.floor(n / 14) + 2);
  let x = 4001n, y = 40n;
  for (let exact = 7; exact < n + 10; exact *= 2) [x, y] = [2n * x * x - 1n, 2n * x * y];
  return String((426880n * x * q * 10n ** BigInt(n - 1)) / (y * t));
}

function report(name: string, n: number, piDigits: (n: number) => string): void {
  const start = performance.now();
  const digits = piDigits(n);
  const ms = performance.now() - start;
  const sum = [...digits].reduce((sum, digit) => sum + Number(digit), 0);
  console.log(`${name}, ${n} digits: ends in ${digits.slice(-10)}, sum of the digits = ${sum}`);
  console.error(`${name}, ${n} digits: ${ms.toFixed(3)} ms`);
}

report("One digit at a time", 1000, oneDigitAtATime);
report("Nine digits at a time", 1000, nineDigitsAtATime);
report("All at once", 1000, allAtOnce);
report("All at once", 10000, allAtOnce);
