;; Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Output: each value rounded to 14 significant digits (D74); the printer handles 1 <= x < 10: 13 decimals, an exact tie going to the even digit, trailing zeros dropped.
;; WebAssembly has no math constants, so e is the literal 2.718281828459045 (the double nearest to e).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "Computed e = ")  ;; 64, 13 bytes
  (data (i32.const 80) "Real e = ")      ;; 80, 9 bytes
  (global $out (mut i32) (i32.const 4096))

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
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; print x (1 <= x < 10) rounded to 14 significant digits, as "d.ddd" without trailing zeros, at least "d.0", then a newline
  (func $put_f64 (param $x f64)
    (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $len i32) (local $start i32) (local $i i32) (local $frac i64)
    (local.set $v (f64.mul (local.get $x) (f64.const 1e13)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; the digit before the point, then the 13 decimals
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $q) (i64.const 10000000000000)))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (i64.const 10000000000000)))
    ;; drop trailing zeros, keep at least one digit
    (local.set $len (i32.const 13))
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                   (i64.eqz (i64.rem_u (local.get $frac) (i64.const 10))))
        (then
          (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
      (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0))))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (local $e0 f64) (local $e f64) (local $n f64) (local $fact f64)
    ;; Brother's formula
    (local.set $e0 (f64.const 0))
    (local.set $e (f64.const 2))
    (local.set $n (f64.const 0))
    (local.set $fact (f64.const 1))
    (block $done
      (loop $iter
        (br_if $done (i32.eqz (f64.gt (f64.sub (local.get $e) (local.get $e0)) (f64.const 1e-15))))
        (local.set $e0 (local.get $e))
        (local.set $n (f64.add (local.get $n) (f64.const 1)))
        (local.set $fact (f64.mul (local.get $fact)
          (f64.mul (f64.mul (f64.const 2) (local.get $n))
                   (f64.add (f64.mul (f64.const 2) (local.get $n)) (f64.const 1)))))
        (local.set $e (f64.add (local.get $e)
          (f64.div (f64.add (f64.mul (f64.const 2) (local.get $n)) (f64.const 2)) (local.get $fact))))
        (br $iter)))
    (call $puts (i32.const 64) (i32.const 13))
    (call $put_f64 (local.get $e))
    (call $puts (i32.const 80) (i32.const 9))
    (call $put_f64 (f64.const 2.718281828459045))
    (call $flush)))
