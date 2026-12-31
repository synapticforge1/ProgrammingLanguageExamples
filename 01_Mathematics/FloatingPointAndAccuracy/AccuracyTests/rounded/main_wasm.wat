;; Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
;; Transliterated from main_ts.ts. ../RESULTS.md compares the languages.
;; f64.nearest sends a half to the even neighbour: 2.5 gives 2, not 3.
;; Note (WebAssembly): there is no logarithm or power instruction and WASI offers none, so $log10 and $pow10 compute them.
;; Note (WebAssembly): neither WebAssembly nor WASI can turn a float into text, so $put_f64 does it, with 17 significant
;; digits, correctly rounded with whole-number arithmetic only.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec for fd_write, 8..11 bytes-written result, 1024.. output buffer
  (global $out (mut i32) (i32.const 1024))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; n in decimal, with zeros in front up to the given width
  (func $put_digits (param $n i64) (param $width i32)
    (if (i32.or (i64.ge_u (local.get $n) (i64.const 10)) (i32.gt_s (local.get $width) (i32.const 1)))
      (then (call $put_digits (i64.div_u (local.get $n) (i64.const 10)) (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; x with 17 significant digits, for 1/256 <= x < 10^16. The part after the point is kept as a whole number of
  ;; 1/2^60 steps, which holds it exactly; 10 times that number still fits in 64 bits.
  (func $put_f64 (param $x f64)
    (local $digits i64) (local $frac i64) (local $decimals i32) (local $scale i64) (local $i i32)
    (local.set $digits (i64.trunc_f64_u (local.get $x)))
    (local.set $frac (i64.trunc_f64_u (f64.mul
      (f64.sub (local.get $x) (f64.trunc (local.get $x))) (f64.const 0x1p60))))
    ;; move digits from $frac to $digits until there are 17
    (block $enough (loop $next
      (br_if $enough (i64.ge_u (local.get $digits) (i64.const 10000000000000000)))
      (local.set $frac (i64.mul (local.get $frac) (i64.const 10)))
      (local.set $digits (i64.add (i64.mul (local.get $digits) (i64.const 10)) (i64.shr_u (local.get $frac) (i64.const 60))))
      (local.set $frac (i64.and (local.get $frac) (i64.const 0x0fffffffffffffff)))
      (local.set $decimals (i32.add (local.get $decimals) (i32.const 1)))
      (br $next)))
    ;; round on what is left, a half to the even digit
    (if (i64.gt_u (i64.add (local.get $frac) (i64.and (local.get $digits) (i64.const 1))) (i64.const 0x0800000000000000))
      (then (local.set $digits (i64.add (local.get $digits) (i64.const 1)))))
    (if (i64.eq (local.get $digits) (i64.const 100000000000000000)) ;; 9.99... became 10.00...
      (then
        (local.set $digits (i64.const 10000000000000000))
        (local.set $decimals (i32.sub (local.get $decimals) (i32.const 1)))))
    (local.set $scale (i64.const 1))
    (loop $power
      (local.set $scale (i64.mul (local.get $scale) (i64.const 10)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $power (i32.lt_s (local.get $i) (local.get $decimals))))
    (call $put_digits (i64.div_u (local.get $digits) (local.get $scale)) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_digits (i64.rem_u (local.get $digits) (local.get $scale)) (local.get $decimals)))

  ;; ---- log10 and powers of 10 ----
  ;; log10(x) for a normal x > 0: x = m 2^e with sqrt(1/2) <= m < sqrt(2), and
  ;; ln(m) = 2 (s + s^3/3 + s^5/5 + ...), s = (m-1)/(m+1)
  (func $log10 (param $x f64) (result f64)
    (local $bits i64) (local $e f64) (local $m f64) (local $s f64) (local $s2 f64) (local $n f64) (local $sum f64)
    (local.set $bits (i64.reinterpret_f64 (local.get $x)))
    (local.set $e (f64.convert_i64_s (i64.sub (i64.shr_u (local.get $bits) (i64.const 52)) (i64.const 1023))))
    (local.set $m (f64.reinterpret_i64 (i64.or
      (i64.and (local.get $bits) (i64.const 0x000fffffffffffff)) (i64.const 0x3ff0000000000000))))
    (if (f64.gt (local.get $m) (f64.const 1.4142135623730951))
      (then
        (local.set $m (f64.div (local.get $m) (f64.const 2)))
        (local.set $e (f64.add (local.get $e) (f64.const 1)))))
    (local.set $s (f64.div (f64.sub (local.get $m) (f64.const 1)) (f64.add (local.get $m) (f64.const 1))))
    (local.set $s2 (f64.mul (local.get $s) (local.get $s)))
    ;; 1 + s^2/3 + s^4/5 + ... + s^24/25, from the last term
    (local.set $n (f64.const 25))
    (loop $next
      (local.set $sum (f64.add (f64.mul (local.get $sum) (local.get $s2)) (f64.div (f64.const 1) (local.get $n))))
      (local.set $n (f64.sub (local.get $n) (f64.const 2)))
      (br_if $next (f64.ge (local.get $n) (f64.const 1))))
    (f64.div
      (f64.add (f64.mul (local.get $e) (f64.const 0.6931471805599453))   ;; ln 2
        (f64.mul (f64.mul (f64.const 2) (local.get $s)) (local.get $sum)))
      (f64.const 2.302585092994046)))   ;; ln 10

  ;; 10^n for 0 <= n <= 22, where every product is exact
  (func $pow10 (param $n i32) (result f64)
    (local $p f64)
    (local.set $p (f64.const 1))
    (block $done (loop $next
      (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
      (local.set $p (f64.mul (local.get $p) (f64.const 10)))
      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (br $next)))
    (local.get $p))

  ;; ---- the test ----
  ;; x without its decimals, as a whole number
  (func $trunc (param $x f64) (result i64)
    (i64.trunc_f64_s (f64.trunc (local.get $x))))

  (func $sciround (param $value f64) (param $sigfigs i32) (result f64)
    (local $sign f64) (local $abs f64) (local $exponent i32) (local $k i32)
    (local $sigfigp1 i64) (local $sigfig i64) (local $wholenumber f64)
    (if (f64.eq (local.get $value) (f64.const 0)) (then (return (f64.const 0))))
    (local.set $sign (select (f64.const -1) (f64.const 1) (f64.lt (local.get $value) (f64.const 0))))
    (local.set $abs (f64.abs (local.get $value)))
    (local.set $exponent (i32.trunc_f64_s (f64.floor (f64.add (call $log10 (local.get $abs)) (f64.const 1)))))
    (local.set $k (i32.sub (local.get $sigfigs) (local.get $exponent)))
    (local.set $sigfigp1 (i64.sub
      (call $trunc (f64.mul (local.get $abs) (call $pow10 (i32.add (local.get $k) (i32.const 1)))))
      (i64.mul (call $trunc (f64.mul (local.get $abs) (call $pow10 (local.get $k)))) (i64.const 10))))
    (local.set $sigfig (i64.sub
      (call $trunc (f64.mul (local.get $abs) (call $pow10 (local.get $k))))
      (i64.mul (call $trunc (f64.mul (local.get $abs) (call $pow10 (i32.sub (local.get $k) (i32.const 1))))) (i64.const 10))))
    (if (i32.and
          (i64.eq (local.get $sigfigp1) (i64.const 5))
          (i64.eqz (i64.rem_s (local.get $sigfig) (i64.const 2))))
      (then (local.set $wholenumber (f64.floor (f64.mul (local.get $abs) (call $pow10 (local.get $k))))))
      (else (local.set $wholenumber (f64.nearest (f64.mul (local.get $abs) (call $pow10 (local.get $k)))))))
    (f64.div (f64.mul (local.get $sign) (local.get $wholenumber)) (call $pow10 (local.get $k))))

  (func $show (param $first i32) (param $last i32)
    (local $num f64)
    (loop $next
      (local.set $num (f64.convert_i32_s (local.get $first)))
      (call $put_f64 (call $sciround (f64.div (local.get $num) (f64.const 9)) (i32.const 10)))
      (call $putc (i32.const 10))
      (if (i32.le_s (local.get $first) (i32.const 18))
        (then
          (call $put_f64 (call $sciround (f64.div (local.get $num) (f64.const 7)) (i32.const 10)))
          (call $putc (i32.const 10))))
      (local.set $first (i32.add (local.get $first) (i32.const 1)))
      (br_if $next (i32.le_s (local.get $first) (local.get $last)))))

  (func (export "_start")
    (call $show (i32.const 1) (i32.const 18))
    (call $show (i32.const 56998) (i32.const 57006))
    (call $flush))
)
