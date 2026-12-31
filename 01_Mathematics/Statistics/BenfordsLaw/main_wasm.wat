;; Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The Fibonacci numbers are exact: 12 limbs of 18 decimal digits (F(1000) has 209 digits), lowest limb first.
;; WebAssembly has no logarithm, so $log10 sums a series.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write      8..11  bytes-written result
  ;;   16..63    scratch for int->text   64..   the column titles
  ;;   128..167  first_digits: ten i32 counts
  ;;   256..351  a: 12 i64 limbs         352..447  b: 12 i64 limbs
  ;;   4096..    output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $field (mut i32) (i32.const 4096)) ;; where the current column starts
  (global $first_digits i32 (i32.const 128))
  (global $a i32 (i32.const 256))
  (global $b i32 (i32.const 352))
  (global $limbs_bytes i32 (i32.const 96))
  (global $base i64 (i64.const 1000000000000000000))
  (global $count i32 (i32.const 1000))

  (data (i32.const 64) "digitactualexpected")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $p) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  ;; writes $v with leading zeros up to $width digits
  (func $put_int (param $v i32) (param $width i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (local.set $width (i32.sub (local.get $width) (i32.const 1)))
      (br_if $digits (i32.or (i32.ne (local.get $v) (i32.const 0))
                             (i32.gt_s (local.get $width) (i32.const 0)))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  ;; six decimals of 0 <= x < 1
  (func $put_fixed6 (param $x f64)
    (call $putc (i32.const 48)) ;; '0'
    (call $putc (i32.const 46)) ;; '.'
    (call $put_int
      (i32.trunc_f64_u (f64.nearest (f64.mul (local.get $x) (f64.const 1000000))))
      (i32.const 6)))

  ;; ends a column: spaces up to 12 characters
  (func $pad
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (i32.sub (global.get $out) (global.get $field)) (i32.const 12)))
        (call $putc (i32.const 32))
        (br $next)))
    (global.set $field (global.get $out)))

  (func $newline
    (call $putc (i32.const 10))
    (global.set $field (global.get $out)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; ---- the logarithm ----
  ;; ln(x) = 2 (s + s^3/3 + s^5/5 + ...) with s = (x - 1) / (x + 1);
  ;; for 1 <= x <= 2, s <= 1/3 and 20 terms reach full precision
  (func $log10 (param $x f64) (result f64)
    (local $s f64) (local $power f64) (local $sum f64) (local $k f64)
    (local.set $s (f64.div (f64.sub (local.get $x) (f64.const 1))
                           (f64.add (local.get $x) (f64.const 1))))
    (local.set $power (local.get $s))
    (local.set $k (f64.const 1))
    (loop $next
      (local.set $sum (f64.add (local.get $sum) (f64.div (local.get $power) (local.get $k))))
      (local.set $power (f64.mul (local.get $power) (f64.mul (local.get $s) (local.get $s))))
      (local.set $k (f64.add (local.get $k) (f64.const 2)))
      (br_if $next (f64.lt (local.get $k) (f64.const 40))))
    (f64.div (f64.mul (f64.const 2) (local.get $sum)) (f64.const 2.302585092994046))) ;; ln(10)

  ;; ---- the Fibonacci numbers ----
  ;; a, b = b, a + b
  (func $step (local $i i32) (local $sum i64) (local $carry i64)
    (loop $next
      (local.set $sum
        (i64.add (local.get $carry)
          (i64.add (i64.load (i32.add (global.get $a) (local.get $i)))
                   (i64.load (i32.add (global.get $b) (local.get $i))))))
      (i64.store (i32.add (global.get $a) (local.get $i))
        (i64.load (i32.add (global.get $b) (local.get $i))))
      (i64.store (i32.add (global.get $b) (local.get $i))
        (i64.rem_u (local.get $sum) (global.get $base)))
      (local.set $carry (i64.div_u (local.get $sum) (global.get $base)))
      (local.set $i (i32.add (local.get $i) (i32.const 8)))
      (br_if $next (i32.lt_u (local.get $i) (global.get $limbs_bytes)))))

  ;; the first decimal digit of a: that of its highest limb that is not zero
  (func $first_digit (result i32) (local $p i32) (local $limb i64)
    (local.set $p (i32.add (global.get $a) (global.get $limbs_bytes)))
    (loop $find
      (local.set $p (i32.sub (local.get $p) (i32.const 8)))
      (local.set $limb (i64.load (local.get $p)))
      (br_if $find (i64.eqz (local.get $limb))))
    (block $done
      (loop $divide
        (br_if $done (i64.lt_u (local.get $limb) (i64.const 10)))
        (local.set $limb (i64.div_u (local.get $limb) (i64.const 10)))
        (br $divide)))
    (i32.wrap_i64 (local.get $limb)))

  (func $digit_count (param $digit i32) (result i32) ;; the address of first_digits[digit]
    (i32.add (global.get $first_digits) (i32.shl (local.get $digit) (i32.const 2))))

  (func (export "_start") (local $i i32) (local $p i32)
    (i64.store (global.get $a) (i64.const 1))
    (i64.store (global.get $b) (i64.const 1))
    (loop $numbers
      (local.set $p (call $digit_count (call $first_digit)))
      (i32.store (local.get $p) (i32.add (i32.load (local.get $p)) (i32.const 1)))
      (call $step)
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $numbers (i32.lt_u (local.get $i) (global.get $count))))

    (call $put_str (i32.const 64) (i32.const 5)) (call $pad) ;; digit
    (call $put_str (i32.const 69) (i32.const 6)) (call $pad) ;; actual
    (call $put_str (i32.const 75) (i32.const 8)) (call $pad) ;; expected
    (call $newline)

    (local.set $i (i32.const 1))
    (loop $rows
      (call $put_int (local.get $i) (i32.const 1)) (call $pad)
      (call $put_fixed6 (f64.div (f64.convert_i32_u (i32.load (call $digit_count (local.get $i))))
                                 (f64.convert_i32_u (global.get $count)))) (call $pad)
      (call $put_fixed6 (call $log10 (f64.add (f64.const 1)
        (f64.div (f64.const 1) (f64.convert_i32_u (local.get $i)))))) (call $pad)
      (call $newline)
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $rows (i32.lt_u (local.get $i) (i32.const 10))))
    (call $flush)))
