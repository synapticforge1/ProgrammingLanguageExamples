;; Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no "%6.3f" formatter: $put_f3 rounds the value to whole thousandths (f64.nearest) and places the point.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result
  ;;   64..95 digit scratch (filled from the end)   1024.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 1024))

  ;; f(t, y): the derivative, passed to $euler as a table index
  (type $deriv (func (param f64 f64) (result f64)))
  (table 1 funcref)
  (elem (i32.const 0) $newtoncooling)

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; store one character in front of the text that starts at p; returns the new start
  (func $prepend (param $p i32) (param $c i32) (result i32)
    (i32.store8 (i32.sub (local.get $p) (i32.const 1)) (local.get $c))
    (i32.sub (local.get $p) (i32.const 1)))

  ;; "%6.3f" (|x| < 1e15)
  (func $put_f3 (param $x f64)
    (local $n i64) (local $p i32) (local $digits i32) (local $neg i32)
    (local.set $n (i64.trunc_f64_s (f64.nearest (f64.mul (f64.abs (local.get $x)) (f64.const 1000)))))
    (local.set $neg (i32.and (f64.lt (local.get $x) (f64.const 0)) (i64.ne (local.get $n) (i64.const 0))))
    (local.set $p (i32.const 96))
    ;; digits from the right, the point after three of them, at least one digit before the point
    (loop $d
      (local.set $p (call $prepend (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))
      (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
      (local.set $digits (i32.add (local.get $digits) (i32.const 1)))
      (if (i32.eq (local.get $digits) (i32.const 3))
        (then (local.set $p (call $prepend (local.get $p) (i32.const 46)))))
      (br_if $d (i32.or (i32.lt_s (local.get $digits) (i32.const 4)) (i64.ne (local.get $n) (i64.const 0)))))
    (if (local.get $neg)
      (then (local.set $p (call $prepend (local.get $p) (i32.const 45)))))
    ;; pad with spaces to 6 columns
    (block $padded (loop $pad
      (br_if $padded (i32.ge_s (i32.sub (i32.const 96) (local.get $p)) (i32.const 6)))
      (local.set $p (call $prepend (local.get $p) (i32.const 32)))
      (br $pad)))
    (loop $copy
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $copy (i32.lt_s (local.get $p) (i32.const 96)))))

  ;; ---- Euler's method ----
  (func $euler (param $f i32) (param $y0 f64) (param $a f64) (param $b f64) (param $h f64)
    (local $t f64) (local $y f64)
    (local.set $t (local.get $a))
    (local.set $y (local.get $y0))
    (block $done (loop $step
      (br_if $done (i32.eqz (f64.le (local.get $t) (local.get $b))))
      (call $put_f3 (local.get $t))
      (call $putc (i32.const 32))
      (call $put_f3 (local.get $y))
      (call $putc (i32.const 10))
      (local.set $t (f64.add (local.get $t) (local.get $h)))
      (local.set $y (f64.add (local.get $y) (f64.mul (local.get $h)
        (call_indirect (type $deriv) (local.get $t) (local.get $y) (local.get $f)))))
      (br $step))))

  ;; Newton's cooling law
  (func $newtoncooling (param $time f64) (param $temp f64) (result f64)
    (f64.mul (f64.const -0.07) (f64.sub (local.get $temp) (f64.const 20))))

  (func (export "_start")
    (call $euler (i32.const 0) (f64.const 100) (f64.const 0) (f64.const 100) (f64.const 10))
    (call $flush)))
