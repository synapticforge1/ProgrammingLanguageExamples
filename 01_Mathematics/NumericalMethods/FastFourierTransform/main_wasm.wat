;; Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no complex type, sin or cos: a complex number is two f64 side by side in memory (re, im), and sin and cos are
;; Taylor series (good to about 1e-15 for the angles used here, -pi < x <= 0), far finer than the three decimals printed.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7   iovec for fd_write      8..11  bytes-written result
  ;;   64..127  the input, 8 f64: 1 1 1 1 0 0 0 0
  ;;   1024..   output buffer (flushed once at the end)
  ;;   4096..   bump heap for the complex arrays (16 bytes per value)
  (data (i32.const 64)
    "\00\00\00\00\00\00\f0\3f\00\00\00\00\00\00\f0\3f\00\00\00\00\00\00\f0\3f\00\00\00\00\00\00\f0\3f")
  (global $out (mut i32) (i32.const 1024))
  (global $heap (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $v) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; x >= 0 with three decimals
  (func $put_fixed3 (param $x f64)
    (local $n i32) (local $frac i32)
    (local.set $n (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 1000)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 1000)))
    (call $putc (i32.const 46))
    (local.set $frac (i32.rem_u (local.get $n) (i32.const 1000)))
    (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $frac) (i32.const 100))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $frac) (i32.const 10)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $frac) (i32.const 10)))))

  ;; ---- sin and cos by Taylor series ----
  ;; the sum of t, -t x^2 / ((n + 1)(n + 2)), ... : from t = x, n = 1 it is sin x; from t = 1, n = 0 it is cos x
  (func $series (param $t f64) (param $n f64) (param $x f64) (result f64)
    (local $s f64)
    (loop $next
      (local.set $s (f64.add (local.get $s) (local.get $t)))
      (local.set $t (f64.neg (f64.div
        (f64.mul (local.get $t) (f64.mul (local.get $x) (local.get $x)))
        (f64.mul (f64.add (local.get $n) (f64.const 1)) (f64.add (local.get $n) (f64.const 2))))))
      (local.set $n (f64.add (local.get $n) (f64.const 2)))
      (br_if $next (f64.lt (local.get $n) (f64.const 40))))
    (local.get $s))
  (func $sin (param $x f64) (result f64)
    (call $series (local.get $x) (f64.const 1) (local.get $x)))
  (func $cos (param $x f64) (result f64)
    (call $series (f64.const 1) (f64.const 0) (local.get $x)))

  ;; ---- complex arrays ----
  (func $alloc (param $n i32) (result i32)
    (local $p i32)
    (local.set $p (global.get $heap))
    (global.set $heap (i32.add (local.get $p) (i32.shl (local.get $n) (i32.const 4))))
    (local.get $p))
  (func $at (param $a i32) (param $i i32) (result i32)
    (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 4))))
  (func $set (param $p i32) (param $re f64) (param $im f64)
    (f64.store (local.get $p) (local.get $re))
    (f64.store offset=8 (local.get $p) (local.get $im)))

  ;; x[start::2], a new array of n values
  (func $every_second (param $x i32) (param $start i32) (param $n i32) (result i32)
    (local $r i32) (local $i i32) (local $p i32)
    (local.set $r (call $alloc (local.get $n)))
    (loop $next
      (local.set $p (call $at (local.get $x) (i32.add (local.get $start) (i32.shl (local.get $i) (i32.const 1)))))
      (call $set (call $at (local.get $r) (local.get $i)) (f64.load (local.get $p)) (f64.load offset=8 (local.get $p)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (local.get $n))))
    (local.get $r))

  ;; the transform of the n values at x: x itself when n <= 1, else a new array
  (func $fft (param $x i32) (param $n i32) (result i32)
    (local $half i32) (local $even i32) (local $odd i32) (local $r i32) (local $k i32)
    (local $angle f64) (local $c f64) (local $s f64) (local $tre f64) (local $tim f64) (local $ore f64) (local $oim f64)
    (if (i32.le_u (local.get $n) (i32.const 1)) (then (return (local.get $x))))
    (local.set $half (i32.shr_u (local.get $n) (i32.const 1)))
    (local.set $even (call $fft (call $every_second (local.get $x) (i32.const 0) (local.get $half)) (local.get $half)))
    (local.set $odd (call $fft (call $every_second (local.get $x) (i32.const 1) (local.get $half)) (local.get $half)))
    (local.set $r (call $alloc (local.get $n)))
    (loop $next
      ;; angle = -2 pi k / n
      (local.set $angle (f64.div
        (f64.mul (f64.const -6.283185307179586) (f64.convert_i32_u (local.get $k)))
        (f64.convert_i32_u (local.get $n))))
      (local.set $c (call $cos (local.get $angle)))
      (local.set $s (call $sin (local.get $angle)))
      ;; t = e^(i angle) * odd[k]
      (local.set $ore (f64.load (call $at (local.get $odd) (local.get $k))))
      (local.set $oim (f64.load offset=8 (call $at (local.get $odd) (local.get $k))))
      (local.set $tre (f64.sub (f64.mul (local.get $c) (local.get $ore)) (f64.mul (local.get $s) (local.get $oim))))
      (local.set $tim (f64.add (f64.mul (local.get $c) (local.get $oim)) (f64.mul (local.get $s) (local.get $ore))))
      ;; r[k] = even[k] + t, r[k + n/2] = even[k] - t
      (call $set (call $at (local.get $r) (local.get $k))
        (f64.add (f64.load (call $at (local.get $even) (local.get $k))) (local.get $tre))
        (f64.add (f64.load offset=8 (call $at (local.get $even) (local.get $k))) (local.get $tim)))
      (call $set (call $at (local.get $r) (i32.add (local.get $k) (local.get $half)))
        (f64.sub (f64.load (call $at (local.get $even) (local.get $k))) (local.get $tre))
        (f64.sub (f64.load offset=8 (call $at (local.get $even) (local.get $k))) (local.get $tim)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $k) (local.get $half))))
    (local.get $r))

  (func (export "_start")
    (local $x i32) (local $r i32) (local $i i32) (local $re f64) (local $im f64)
    ;; the real input as complex values
    (local.set $x (call $alloc (i32.const 8)))
    (loop $load
      (call $set (call $at (local.get $x) (local.get $i))
        (f64.load offset=64 (i32.shl (local.get $i) (i32.const 3))) (f64.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $load (i32.lt_u (local.get $i) (i32.const 8))))
    (local.set $r (call $fft (local.get $x) (i32.const 8)))
    ;; print the magnitudes
    (local.set $i (i32.const 0))
    (loop $print
      (if (local.get $i) (then (call $putc (i32.const 32))))
      (local.set $re (f64.load (call $at (local.get $r) (local.get $i))))
      (local.set $im (f64.load offset=8 (call $at (local.get $r) (local.get $i))))
      (call $put_fixed3 (f64.sqrt
        (f64.add (f64.mul (local.get $re) (local.get $re)) (f64.mul (local.get $im) (local.get $im)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $print (i32.lt_u (local.get $i) (i32.const 8))))
    (call $putc (i32.const 10))
    (call $flush)))
