;; Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (type $fun (func (param f64) (result f64)))
  (table 1 funcref)
  (elem (i32.const 0) $f)

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..95 the texts   4096.. output buffer (flushed once at the end)
  (data (i32.const 16) "t0 = ")              ;; 5 bytes
  (data (i32.const 24) " : ")                ;; 3 bytes
  (data (i32.const 32) "no answer\n")        ;; 10 bytes
  (data (i32.const 48) "spurious solution\n") ;; 18 bytes
  (data (i32.const 72) "intersection at (")  ;; 17 bytes
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32)
    (local $i i32)
    (loop $next
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $len)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; x (-10 < x < 10) with the decimals that $scale, a power of ten, gives (never an exact tie here)
  (func $put_fixed (param $x f64) (param $scale i64)
    (local $v i64)
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45)))) ;; '-'
    (local.set $v (i64.trunc_f64_s (f64.nearest
      (f64.mul (f64.abs (local.get $x)) (f64.convert_i64_s (local.get $scale))))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
    (call $putc (i32.const 46)) ;; '.'
    (loop $digit
      (local.set $v (i64.rem_u (local.get $v) (local.get $scale)))
      (local.set $scale (i64.div_u (local.get $scale) (i64.const 10)))
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
      (br_if $digit (i64.gt_u (local.get $scale) (i64.const 1)))))

  ;; ---- the task ----
  ;; $func is an index into the function table
  (func $aitken (param $func i32) (param $p0 f64) (result f64)
    (local $p1 f64) (local $p2 f64) (local $p1m0 f64)
    (local.set $p1 (call_indirect (type $fun) (local.get $p0) (local.get $func)))
    (local.set $p2 (call_indirect (type $fun) (local.get $p1) (local.get $func)))
    (local.set $p1m0 (f64.sub (local.get $p1) (local.get $p0)))
    (f64.sub
      (local.get $p0)
      (f64.div
        (f64.mul (local.get $p1m0) (local.get $p1m0))
        (f64.add (f64.sub (local.get $p2) (f64.mul (f64.const 2) (local.get $p1))) (local.get $p0)))))

  ;; NaN when the tolerance is not met
  (func $steffensen_aitken (param $func i32) (param $pinit f64) (param $tol f64) (param $maxiter i32) (result f64)
    (local $p0 f64) (local $p f64) (local $iter i32)
    (local.set $p0 (local.get $pinit))
    (local.set $p (call $aitken (local.get $func) (local.get $p0)))
    (local.set $iter (i32.const 1))
    (block $done (loop $next
      (br_if $done (i32.eqz (f64.gt (f64.abs (f64.sub (local.get $p) (local.get $p0))) (local.get $tol))))
      (br_if $done (i32.ge_s (local.get $iter) (local.get $maxiter)))
      (local.set $p0 (local.get $p))
      (local.set $p (call $aitken (local.get $func) (local.get $p0)))
      (local.set $iter (i32.add (local.get $iter) (i32.const 1)))
      (br $next)))
    (if (f64.gt (f64.abs (f64.sub (local.get $p) (local.get $p0))) (local.get $tol))
      (then (return (f64.const nan))))
    (local.get $p))

  (func $de_casteljau (param $c0 f64) (param $c1 f64) (param $c2 f64) (param $t f64) (result f64)
    (local $s f64) (local $c01 f64) (local $c12 f64)
    (local.set $s (f64.sub (f64.const 1) (local.get $t)))
    (local.set $c01 (f64.add (f64.mul (local.get $s) (local.get $c0)) (f64.mul (local.get $t) (local.get $c1))))
    (local.set $c12 (f64.add (f64.mul (local.get $s) (local.get $c1)) (f64.mul (local.get $t) (local.get $c2))))
    (f64.add (f64.mul (local.get $s) (local.get $c01)) (f64.mul (local.get $t) (local.get $c12))))

  (func $x_convex_left_parabola (param $t f64) (result f64)
    (call $de_casteljau (f64.const 2) (f64.const -8) (f64.const 2) (local.get $t)))

  (func $y_convex_right_parabola (param $t f64) (result f64)
    (call $de_casteljau (f64.const 1) (f64.const 2) (f64.const 3) (local.get $t)))

  ;; 5 * x * x + y - 5
  (func $implicit_equation (param $x f64) (param $y f64) (result f64)
    (f64.sub
      (f64.add (f64.mul (f64.mul (f64.const 5) (local.get $x)) (local.get $x)) (local.get $y))
      (f64.const 5)))

  (func $f (type $fun) (param $t f64) (result f64)
    (f64.add
      (call $implicit_equation
        (call $x_convex_left_parabola (local.get $t))
        (call $y_convex_right_parabola (local.get $t)))
      (local.get $t)))

  (func (export "_start")
    (local $t0 f64) (local $t f64) (local $x f64) (local $y f64) (local $i i32)
    (loop $start
      (call $puts (i32.const 16) (i32.const 5))
      (call $put_fixed (local.get $t0) (i64.const 10))
      (call $puts (i32.const 24) (i32.const 3))
      (local.set $t (call $steffensen_aitken (i32.const 0) (local.get $t0) (f64.const 0.00000001) (i32.const 1000)))
      (if (f64.ne (local.get $t) (local.get $t)) ;; only NaN differs from itself
        (then (call $puts (i32.const 32) (i32.const 10)))
        (else
          (local.set $x (call $x_convex_left_parabola (local.get $t)))
          (local.set $y (call $y_convex_right_parabola (local.get $t)))
          (if (f64.le (f64.abs (call $implicit_equation (local.get $x) (local.get $y))) (f64.const 0.000001))
            (then
              (call $puts (i32.const 72) (i32.const 17))
              (call $put_fixed (local.get $x) (i64.const 10000000000))
              (call $putc (i32.const 44))  ;; ','
              (call $putc (i32.const 32))
              (call $put_fixed (local.get $y) (i64.const 10000000000))
              (call $putc (i32.const 41))  ;; ')'
              (call $putc (i32.const 10)))
            (else (call $puts (i32.const 48) (i32.const 18))))))
      (local.set $t0 (f64.add (local.get $t0) (f64.const 0.1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $start (i32.lt_s (local.get $i) (i32.const 11))))
    (call $flush))
)
