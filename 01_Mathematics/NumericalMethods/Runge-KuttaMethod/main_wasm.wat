;; Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..32 text " (relative error:"
  ;;   64..95 number scratch (filled from the end)
  ;;   1024.. vx (101 f64)   2048.. vy (101 f64)   4096.. output buffer (flushed once at the end)
  (data (i32.const 16) " (relative error:")
  (global $out (mut i32) (i32.const 4096))
  (global $p (mut i32) (i32.const 96)) ;; start of the number text in the scratch

  ;; f(x, y): the derivative, passed to $rk4 as a table index
  (type $deriv (func (param f64 f64) (result f64)))
  (table 1 funcref)
  (elem (i32.const 0) $f)

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $s i32) (param $len i32)
    (memory.copy (global.get $out) (local.get $s) (local.get $len))
    (global.set $out (i32.add (global.get $out) (local.get $len))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; store one character in front of the number text
  (func $prepend (param $c i32)
    (global.set $p (i32.sub (global.get $p) (i32.const 1)))
    (i32.store8 (global.get $p) (local.get $c)))

  ;; the digits of n in front of the number text, at least min of them, with a point after the last `decimals` ones
  (func $prepend_digits (param $n i64) (param $decimals i32) (param $min i32)
    (local $digits i32)
    (loop $d
      (call $prepend (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10)))))
      (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
      (local.set $digits (i32.add (local.get $digits) (i32.const 1)))
      (if (i32.eq (local.get $digits) (local.get $decimals))
        (then (call $prepend (i32.const 46))))
      (br_if $d (i32.or (i32.lt_s (local.get $digits) (local.get $min)) (i64.ne (local.get $n) (i64.const 0))))))

  ;; print the number text right-aligned in width columns and empty the scratch
  (func $put_number (param $width i32)
    (block $padded (loop $pad
      (br_if $padded (i32.ge_s (i32.sub (i32.const 96) (global.get $p)) (local.get $width)))
      (call $prepend (i32.const 32))
      (br $pad)))
    (call $put_str (global.get $p) (i32.sub (i32.const 96) (global.get $p)))
    (global.set $p (i32.const 96)))

  ;; Note (WebAssembly): there is no float-to-text conversion, so $put_fixed and $put_exp round to a whole number of
  ;; last digits (f64.nearest) and write that number with 64-bit integers.
  ;; "%<width>.<decimals>f" for x >= 0; unit is 10 to the power decimals
  (func $put_fixed (param $x f64) (param $decimals i32) (param $unit f64) (param $width i32)
    (call $prepend_digits (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (local.get $unit))))
      (local.get $decimals) (i32.add (local.get $decimals) (i32.const 1)))
    (call $put_number (local.get $width)))

  ;; "%+12.4e"
  (func $put_exp (param $x f64)
    (local $m f64) (local $e i32) (local $n i64)
    (local.set $m (f64.abs (local.get $x)))
    (if (f64.ne (local.get $m) (f64.const 0)) (then
      (block $big (loop $up
        (br_if $big (f64.ge (local.get $m) (f64.const 1)))
        (local.set $m (f64.mul (local.get $m) (f64.const 10)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $up)))
      (block $small (loop $down
        (br_if $small (f64.lt (local.get $m) (f64.const 10)))
        (local.set $m (f64.div (local.get $m) (f64.const 10)))
        (local.set $e (i32.add (local.get $e) (i32.const 1)))
        (br $down)))))
    (local.set $n (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $m) (f64.const 10000)))))
    (if (i64.eq (local.get $n) (i64.const 100000)) (then ;; 9.99999 rounds up
      (local.set $n (i64.const 10000))
      (local.set $e (i32.add (local.get $e) (i32.const 1)))))
    (call $prepend_digits
      (i64.extend_i32_s (select (i32.sub (i32.const 0) (local.get $e)) (local.get $e) (i32.lt_s (local.get $e) (i32.const 0))))
      (i32.const 0) (i32.const 2))
    (call $prepend (select (i32.const 45) (i32.const 43) (i32.lt_s (local.get $e) (i32.const 0))))
    (call $prepend (i32.const 101)) ;; e
    (call $prepend_digits (local.get $n) (i32.const 4) (i32.const 5))
    (call $prepend (select (i32.const 45) (i32.const 43) (f64.lt (local.get $x) (f64.const 0))))
    (call $put_number (i32.const 12)))

  ;; ---- the Runge-Kutta method ----
  ;; store point i in vx and vy
  (func $store (param $i i32) (param $x f64) (param $y f64)
    (f64.store (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3))) (local.get $x))
    (f64.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 3))) (local.get $y)))

  (func $rk4 (param $f i32) (param $x0 f64) (param $y0 f64) (param $x1 f64) (param $n i32)
    (local $h f64) (local $x f64) (local $y f64) (local $i i32)
    (local $k1 f64) (local $k2 f64) (local $k3 f64) (local $k4 f64)
    (local.set $h (f64.div (f64.sub (local.get $x1) (local.get $x0)) (f64.convert_i32_s (local.get $n))))
    (local.set $x (local.get $x0))
    (local.set $y (local.get $y0))
    (call $store (i32.const 0) (local.get $x) (local.get $y))
    (local.set $i (i32.const 1))
    (loop $step
      (local.set $k1 (f64.mul (local.get $h)
        (call_indirect (type $deriv) (local.get $x) (local.get $y) (local.get $f))))
      (local.set $k2 (f64.mul (local.get $h)
        (call_indirect (type $deriv)
          (f64.add (local.get $x) (f64.mul (f64.const 0.5) (local.get $h)))
          (f64.add (local.get $y) (f64.mul (f64.const 0.5) (local.get $k1))) (local.get $f))))
      (local.set $k3 (f64.mul (local.get $h)
        (call_indirect (type $deriv)
          (f64.add (local.get $x) (f64.mul (f64.const 0.5) (local.get $h)))
          (f64.add (local.get $y) (f64.mul (f64.const 0.5) (local.get $k2))) (local.get $f))))
      (local.set $k4 (f64.mul (local.get $h)
        (call_indirect (type $deriv)
          (f64.add (local.get $x) (local.get $h))
          (f64.add (local.get $y) (local.get $k3)) (local.get $f))))
      (local.set $x (f64.add (local.get $x0) (f64.mul (f64.convert_i32_s (local.get $i)) (local.get $h))))
      ;; y + (k1 + k2 + k2 + k3 + k3 + k4) / 6
      (local.set $y (f64.add (local.get $y) (f64.div
        (f64.add (f64.add (f64.add (f64.add (f64.add
          (local.get $k1) (local.get $k2)) (local.get $k2)) (local.get $k3)) (local.get $k3)) (local.get $k4))
        (f64.const 6))))
      (call $store (local.get $i) (local.get $x) (local.get $y))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $step (i32.le_s (local.get $i) (local.get $n)))))

  ;; the differential equation
  (func $f (param $x f64) (param $y f64) (result f64)
    (f64.mul (local.get $x) (f64.sqrt (local.get $y))))

  (func (export "_start")
    (local $i i32) (local $x f64) (local $y f64) (local $q f64)
    (call $rk4 (i32.const 0) (f64.const 0) (f64.const 1) (f64.const 10) (i32.const 100))
    (loop $print
      (local.set $x (f64.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3)))))
      (local.set $y (f64.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 3)))))
      (local.set $q (f64.add (f64.const 4) (f64.mul (local.get $x) (local.get $x))))
      (call $putc (i32.const 121)) ;; y
      (call $putc (i32.const 40))  ;; (
      (call $put_fixed (local.get $x) (i32.const 1) (f64.const 10) (i32.const 4))
      (call $putc (i32.const 41))  ;; )
      (call $putc (i32.const 32))
      (call $putc (i32.const 61))  ;; =
      (call $put_fixed (local.get $y) (i32.const 5) (f64.const 100000) (i32.const 10))
      (call $put_str (i32.const 16) (i32.const 17))
      (call $put_exp (f64.sub (local.get $y) (f64.div (f64.mul (local.get $q) (local.get $q)) (f64.const 16))))
      (call $putc (i32.const 41))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 10)))
      (br_if $print (i32.le_s (local.get $i) (i32.const 100))))
    (call $flush)))
