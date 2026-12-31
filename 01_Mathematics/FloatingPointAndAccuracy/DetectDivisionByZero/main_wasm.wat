;; Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
;; Transliterated from main_v.v (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. i32.div_s traps and a trap cannot be caught, so the f64 quotient is tested
;; (infinite or NaN means a zero divisor, as main_v.v does). Only whole-number quotients are printed (as "N.0"): enough here.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 digit scratch, 128.. message text, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 128) "Attempt to divide by zero\n")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i64) (local $p i32)
    (if (i64.lt_s (local.get $v) (i64.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $v (i64.sub (i64.const 0) (local.get $v)))))
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.wrap_i64 (i64.add (i64.const 48) (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $put_msg (local $i i32)
    (loop $next
      (call $putc (i32.load8_u (i32.add (i32.const 128) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 26)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; the quotient is infinite or NaN exactly when the divisor was zero
  (func $div_check (param $x f64) (param $y f64) (local $q f64)
    (local.set $q (f64.div (local.get $x) (local.get $y)))
    (if (i32.or
          (f64.ne (local.get $q) (local.get $q))
          (f64.eq (f64.abs (local.get $q)) (f64.const inf)))
      (then (call $put_msg))
      (else
        (call $put_int (i64.trunc_f64_s (local.get $q)))
        (call $putc (i32.const 46))
        (call $putc (i32.const 48))
        (call $putc (i32.const 10)))))

  (func $main (export "_start")
    (call $div_check (f64.const 0) (f64.const 40))
    (call $div_check (f64.const 40) (f64.const 0))
    (call $flush))
)
