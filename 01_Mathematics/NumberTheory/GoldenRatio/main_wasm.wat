;; Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The printer $put_f64 gives a float to 14 significant digits (D74), an exact tie going to the even digit, in the form of Python's
;; repr: scale by a power of ten (exact up to 1e22) so the value has 14 digits before the point, round, extract the digits, place the point and the exponent.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        192..205  the 14 digits of a number     4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "Final value of phi : ")      ;; 64, 21 bytes
  (data (i32.const 96) "Number of iterations : ")    ;; 96, 23 bytes
  (data (i32.const 128) "Error (approx) : ")         ;; 128, 17 bytes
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
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; n zeros
  (func $zeros (param $n i32)
    (block $done
      (loop $z
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 48))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $z))))

  ;; the digits from index $from up to (not including) $to
  (func $digits (param $from i32) (param $to i32)
    (block $done
      (loop $d
        (br_if $done (i32.ge_s (local.get $from) (local.get $to)))
        (call $putc (i32.load8_u (i32.add (i32.const 192) (local.get $from))))
        (local.set $from (i32.add (local.get $from) (i32.const 1)))
        (br $d))))

  ;; ---- printing a float: 14 significant digits, shortest form like Python's repr ----
  (func $put_f64 (param $x f64)
    (local $a f64) (local $s f64) (local $k i32) (local $v f64) (local $n f64) (local $d f64)
    (local $q i64) (local $i i32) (local $len i32) (local $e i32) (local $ae i32)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45))))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $s (f64.const 1))
    (block $up_done
      (loop $up
        (br_if $up_done (f64.ge (f64.mul (local.get $a) (local.get $s)) (f64.const 1e13)))
        (local.set $s (f64.mul (local.get $s) (f64.const 10)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $up)))
    (block $down_done
      (loop $down
        (br_if $down_done (f64.lt (f64.mul (local.get $a) (local.get $s)) (f64.const 1e14)))
        (local.set $s (f64.div (local.get $s) (f64.const 10)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $down)))
    (local.set $v (f64.mul (local.get $a) (local.get $s)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; the 14 digits into 192..205
    (local.set $i (i32.const 13))
    (loop $ex
      (i32.store8 (i32.add (i32.const 192) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $q) (i64.const 10)))))
      (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $ex (i32.ge_s (local.get $i) (i32.const 0))))
    ;; drop trailing zeros, keep one digit
    (local.set $len (i32.const 14))
    (block $tz_done
      (loop $tz
        (br_if $tz_done (i32.le_s (local.get $len) (i32.const 1)))
        (br_if $tz_done (i32.ne (i32.load8_u (i32.add (i32.const 191) (local.get $len))) (i32.const 48)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $tz)))
    (local.set $e (i32.sub (i32.const 13) (local.get $k)))
    (local.set $ae (select (i32.sub (i32.const 0) (local.get $e)) (local.get $e) (i32.lt_s (local.get $e) (i32.const 0))))
    (if (i32.or (i32.lt_s (local.get $e) (i32.const -4)) (i32.ge_s (local.get $e) (i32.const 16)))
      (then
        ;; d.ddde-06
        (call $digits (i32.const 0) (i32.const 1))
        (if (i32.gt_s (local.get $len) (i32.const 1))
          (then (call $putc (i32.const 46)) (call $digits (i32.const 1) (local.get $len))))
        (call $putc (i32.const 101))
        (call $putc (select (i32.const 45) (i32.const 43) (i32.lt_s (local.get $e) (i32.const 0))))
        (if (i32.lt_s (local.get $ae) (i32.const 10)) (then (call $putc (i32.const 48))))
        (call $put_int (local.get $ae)))
      (else
        (if (i32.lt_s (local.get $e) (i32.const 0))
          (then
            ;; 0.000ddd
            (call $putc (i32.const 48)) (call $putc (i32.const 46))
            (call $zeros (i32.sub (local.get $ae) (i32.const 1)))
            (call $digits (i32.const 0) (local.get $len)))
          (else
            (if (i32.le_s (local.get $len) (i32.add (local.get $e) (i32.const 1)))
              (then
                ;; ddd000.0
                (call $digits (i32.const 0) (local.get $len))
                (call $zeros (i32.sub (i32.add (local.get $e) (i32.const 1)) (local.get $len)))
                (call $putc (i32.const 46)) (call $putc (i32.const 48)))
              (else
                ;; d.ddd
                (call $digits (i32.const 0) (i32.add (local.get $e) (i32.const 1)))
                (call $putc (i32.const 46))
                (call $digits (i32.add (local.get $e) (i32.const 1)) (local.get $len)))))))))

  (func (export "_start")
    (local $old f64) (local $phi f64) (local $iters i32) (local $actual f64)
    (local.set $old (f64.const 1))
    (local.set $phi (f64.const 1))
    (loop $iter
      (local.set $phi (f64.add (f64.const 1) (f64.div (f64.const 1) (local.get $old))))
      (local.set $iters (i32.add (local.get $iters) (i32.const 1)))
      (if (f64.gt (f64.abs (f64.sub (local.get $phi) (local.get $old))) (f64.const 1e-5))
        (then (local.set $old (local.get $phi)) (br $iter))))
    (call $puts (i32.const 64) (i32.const 21))
    (call $put_f64 (local.get $phi))
    (call $putc (i32.const 10))
    (local.set $actual (f64.div (f64.add (f64.const 1) (f64.sqrt (f64.const 5))) (f64.const 2)))
    (call $puts (i32.const 96) (i32.const 23))
    (call $put_int (local.get $iters))
    (call $putc (i32.const 10))
    (call $puts (i32.const 128) (i32.const 17))
    (call $put_f64 (f64.sub (local.get $phi) (local.get $actual)))
    (call $putc (i32.const 10))
    (call $flush)))
