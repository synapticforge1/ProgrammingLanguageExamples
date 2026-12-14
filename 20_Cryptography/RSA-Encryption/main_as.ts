// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no big integer, so this file holds the minimal arithmetic the task needs: a 192-bit unsigned
// number (6 x 32-bit limbs) with add, subtract, compare, multiply and divide by a small number, and modular
// multiplication by double-and-add (n is 143 bits, so every sum stays below 2^144).
const LIMBS = 6;

function bigNew(): StaticArray<u32> {
  return new StaticArray<u32>(LIMBS);
}

function copyOf(a: StaticArray<u32>): StaticArray<u32> {
  const r = bigNew();
  for (let i = 0; i < LIMBS; i++) r[i] = a[i];
  return r;
}

// x = x * m + a
function mulSmallAdd(x: StaticArray<u32>, m: u32, a: u32): void {
  let carry: u64 = a;
  for (let i = 0; i < LIMBS; i++) {
    const t: u64 = <u64>x[i] * <u64>m + carry;
    x[i] = <u32>t;
    carry = t >> 32;
  }
}

// x = x / m, returns the remainder
function divSmall(x: StaticArray<u32>, m: u32): u32 {
  let rem: u64 = 0;
  for (let i = LIMBS - 1; i >= 0; i--) {
    const t: u64 = (rem << 32) | <u64>x[i];
    x[i] = <u32>(t / <u64>m);
    rem = t % <u64>m;
  }
  return <u32>rem;
}

function isZero(x: StaticArray<u32>): bool {
  for (let i = 0; i < LIMBS; i++) if (x[i] != 0) return false;
  return true;
}

function cmp(a: StaticArray<u32>, b: StaticArray<u32>): i32 {
  for (let i = LIMBS - 1; i >= 0; i--) {
    if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
  }
  return 0;
}

function add(a: StaticArray<u32>, b: StaticArray<u32>): StaticArray<u32> {
  const r = bigNew();
  let carry: u64 = 0;
  for (let i = 0; i < LIMBS; i++) {
    const t: u64 = <u64>a[i] + <u64>b[i] + carry;
    r[i] = <u32>t;
    carry = t >> 32;
  }
  return r;
}

function sub(a: StaticArray<u32>, b: StaticArray<u32>): StaticArray<u32> { // a >= b
  const r = bigNew();
  let borrow: i64 = 0;
  for (let i = 0; i < LIMBS; i++) {
    const t: i64 = <i64>a[i] - <i64>b[i] - borrow;
    borrow = t < 0 ? 1 : 0;
    r[i] = <u32>t;
  }
  return r;
}

function addmod(a: StaticArray<u32>, b: StaticArray<u32>, n: StaticArray<u32>): StaticArray<u32> { // a, b < n
  let s = add(a, b);
  if (cmp(s, n) >= 0) s = sub(s, n);
  return s;
}

function mulmod(a: StaticArray<u32>, b: StaticArray<u32>, n: StaticArray<u32>): StaticArray<u32> {
  let r = bigNew();
  for (let i = LIMBS * 32 - 1; i >= 0; i--) {
    r = addmod(r, r, n);
    if (((b[i / 32] >>> (<u32>i % 32)) & 1) == 1) r = addmod(r, a, n);
  }
  return r;
}

function powmod(baseIn: StaticArray<u32>, expIn: StaticArray<u32>, n: StaticArray<u32>): StaticArray<u32> {
  let base = copyOf(baseIn);
  const exp = copyOf(expIn);
  let result = bigNew();
  result[0] = 1;
  while (!isZero(exp)) {
    if ((exp[0] & 1) == 1) result = mulmod(result, base, n);
    base = mulmod(base, base, n);
    divSmall(exp, 2);
  }
  return result;
}

function parseDec(s: string): StaticArray<u32> {
  const r = bigNew();
  for (let i = 0; i < s.length; i++) mulSmallAdd(r, 10, <u32>(s.charCodeAt(i) - 48));
  return r;
}

function toDec(v: StaticArray<u32>): string {
  const x = copyOf(v);
  let out = "";
  do {
    out = String.fromCharCode(48 + <i32>divSmall(x, 10)) + out;
  } while (!isZero(x));
  return out;
}

function show(label: string, value: string): void {
  let pad = "";
  for (let i = label.length; i < 24; i++) pad += " ";
  console.log(label + pad + " " + value);
}

const n = parseDec("9516311845790656153499716760847001433441357"); // p*q = modulus
const e = parseDec("65537");
const d = parseDec("5617843187844953170308463622230283376298685");

const message = "Rosetta Code!";
show("message", message);

const hexDigits = "0123456789abcdef";
let hex = "b'";
const pt = bigNew();
for (let i = 0; i < message.length; i++) {
  const c = message.charCodeAt(i);
  hex += hexDigits.charAt(c >> 4) + hexDigits.charAt(c & 15);
  mulSmallAdd(pt, 256, <u32>c);
}
hex += "'";
show("hex data", hex);

show("plain text integer", toDec(pt));
if (cmp(pt, n) > 0) throw new Error("plain text too large for key");

const ct = powmod(pt, e, n);
show("encrypted text integer", toDec(ct));

const dt = powmod(ct, d, n);
show("decrypted text integer", toDec(dt));

const copy = copyOf(dt);
let text = "";
while (!isZero(copy)) text = String.fromCharCode(<i32>divSmall(copy, 256)) + text;
show("message", text);
