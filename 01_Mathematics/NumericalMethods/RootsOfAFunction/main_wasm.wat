;; Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The printer (put_exp) writes x like C's %e: it scales x into 1 <= m < 10, rounds m * 10^6 and places the point.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..47 the two texts   4096.. output buffer (flushed once at the end)
  (data (i32.const 16) "Root found at ")    ;; 14 bytes
  (data (i32.const 32) "Root found near ")  ;; 16 bytes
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

  ;; n in decimal, with leading zeros up to $width digits
  (func $put_int (param $n i32) (param $width i32)
    (if (i32.or (i32.ge_u (local.get $n) (i32.const 10)) (i32.gt_s (local.get $width) (i32.const 1)))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)) (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; x with six decimals and an exponent of at least two digits
  (func $put_exp (param $x f64)
    (local $m f64) (local $e i32) (local $digits i32)
    (local.set $m (f64.abs (local.get $x)))
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45))))
    (block $done (loop $down
      (br_if $done (f64.lt (local.get $m) (f64.const 10)))
      (local.set $m (f64.div (local.get $m) (f64.const 10)))
      (local.set $e (i32.add (local.get $e) (i32.const 1)))
      (br $down)))
    (if (f64.gt (local.get $m) (f64.const 0)) (then
      (block $done (loop $up
        (br_if $done (f64.ge (local.get $m) (f64.const 1)))
        (local.set $m (f64.mul (local.get $m) (f64.const 10)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $up)))))
    (local.set $digits (i32.trunc_f64_u (f64.nearest (f64.mul (local.get $m) (f64.const 1000000)))))
    (if (i32.ge_u (local.get $digits) (i32.const 10000000)) (then ;; 9.9999996 rounds up to 10
      (local.set $digits (i32.const 1000000))
      (local.set $e (i32.add (local.get $e) (i32.const 1)))))
    (call $put_int (i32.div_u (local.get $digits) (i32.const 1000000)) (i32.const 1))
    (call $putc (i32.const 46)) ;; '.'
    (call $put_int (i32.rem_u (local.get $digits) (i32.const 1000000)) (i32.const 6))
    (call $putc (i32.const 101)) ;; 'e'
    (if (i32.lt_s (local.get $e) (i32.const 0))
      (then (call $putc (i32.const 45)) (local.set $e (i32.sub (i32.const 0) (local.get $e))))
      (else (call $putc (i32.const 43))))
    (call $put_int (local.get $e) (i32.const 2)))

  ;; ---- the task ----
  ;; f(x) = x*x*x - 3*x*x + 2*x
  (func $f (param $x f64) (result f64)
    (f64.add
      (f64.sub
        (f64.mul (f64.mul (local.get $x) (local.get $x)) (local.get $x))
        (f64.mul (f64.mul (f64.const 3) (local.get $x)) (local.get $x)))
      (f64.mul (f64.const 2) (local.get $x))))

  (func (export "_start")
    (local $x f64) (local $value f64) (local $s i32)
    (local.set $x (f64.const -1))
    (local.set $s (f64.gt (call $f (local.get $x)) (f64.const 0)))
    (block $done (loop $scan
      (br_if $done (f64.gt (local.get $x) (f64.const 3)))
      (local.set $value (call $f (local.get $x)))
      (if (f64.eq (local.get $value) (f64.const 0))
        (then
          (call $puts (i32.const 16) (i32.const 14))
          (call $put_exp (local.get $x))
          (call $putc (i32.const 10)))
        (else (if (i32.ne (f64.gt (local.get $value) (f64.const 0)) (local.get $s)) (then
          (call $puts (i32.const 32) (i32.const 16))
          (call $put_exp (local.get $x))
          (call $putc (i32.const 10))))))
      (local.set $s (f64.gt (local.get $value) (f64.const 0)))
      (local.set $x (f64.add (local.get $x) (f64.const 0.001)))
      (br $scan)))
    (call $flush))
)
