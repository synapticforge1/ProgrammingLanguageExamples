;; Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Output: a whole number prints as an integer, any other value as its decimal fraction rounded to 14 places with trailing zeros dropped (-0.1).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for number text
  ;;   100..    text pieces (data below)
  ;;   1024     x coordinates (10 f64)  1104  y coordinates (10 f64)
  ;;   1200     kept indices (i32, up to 10)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $n (mut i32) (i32.const 0))

  (data (i32.const 100) "LineString [")   ;; 12 bytes
  (data (i32.const 112) ", ")              ;; 2
  (data (i32.const 114) "[")               ;; 1
  (data (i32.const 115) "]\n")             ;; "]" then newline

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (loop $next
      (if (i32.gt_s (local.get $len) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $next)))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; whole numbers as integers; others as sign, integer part, "." and the fraction (14 places, trailing zeros dropped)
  (func $put_num (param $v f64) (local $a f64) (local $n i64) (local $p i32) (local $last i32)
    (if (f64.lt (local.get $v) (f64.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $v (f64.neg (local.get $v)))))
    (local.set $a (f64.floor (local.get $v)))
    (call $put_int (i32.trunc_f64_s (local.get $a)))
    (if (f64.ne (local.get $v) (local.get $a))
      (then
        (call $putc (i32.const 46))
        (local.set $n (i64.trunc_f64_s
          (f64.nearest (f64.mul (f64.sub (local.get $v) (local.get $a)) (f64.const 1e14)))))
        (local.set $p (i32.const 13))
        (loop $fill
          (i32.store8 (i32.add (i32.const 16) (local.get $p))
            (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10)))))
          (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
          (local.set $p (i32.sub (local.get $p) (i32.const 1)))
          (br_if $fill (i32.ge_s (local.get $p) (i32.const 0))))
        (local.set $last (i32.const 13))
        (block $done
          (loop $trim
            (br_if $done (i32.ne (i32.load8_u (i32.add (i32.const 16) (local.get $last))) (i32.const 48)))
            (br_if $done (i32.eqz (local.get $last)))
            (local.set $last (i32.sub (local.get $last) (i32.const 1)))
            (br $trim)))
        (local.set $p (i32.const 0))
        (loop $emit
          (call $putc (i32.load8_u (i32.add (i32.const 16) (local.get $p))))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (br_if $emit (i32.le_s (local.get $p) (local.get $last)))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- points ----
  (func $setpt (param $i i32) (param $x f64) (param $y f64)
    (f64.store (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3))) (local.get $x))
    (f64.store (i32.add (i32.const 1104) (i32.shl (local.get $i) (i32.const 3))) (local.get $y)))

  (func $x (param $i i32) (result f64)
    (f64.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3)))))
  (func $y (param $i i32) (result f64)
    (f64.load (i32.add (i32.const 1104) (i32.shl (local.get $i) (i32.const 3)))))

  ;; distance from point p to the line through a and b
  (func $dist (param $p i32) (param $a i32) (param $b i32) (result f64)
    (local $dx f64) (local $dy f64) (local $mag f64)
    (local.set $dx (f64.sub (call $x (local.get $b)) (call $x (local.get $a))))
    (local.set $dy (f64.sub (call $y (local.get $b)) (call $y (local.get $a))))
    (local.set $mag (f64.sqrt (f64.add (f64.mul (local.get $dx) (local.get $dx)) (f64.mul (local.get $dy) (local.get $dy)))))
    (if (result f64) (f64.gt (local.get $mag) (f64.const 0))
      (then
        (f64.div
          (f64.abs
            (f64.sub
              (f64.mul (f64.sub (call $y (local.get $p)) (call $y (local.get $a))) (local.get $dx))
              (f64.mul (f64.sub (call $x (local.get $p)) (call $x (local.get $a))) (local.get $dy))))
          (local.get $mag)))
      (else (f64.const 0))))

  ;; appends the indices kept between start and end to the list at 1200 ($n counts them)
  (func $simplify (param $start i32) (param $end i32)
    (local $i i32) (local $index i32) (local $maxd f64) (local $d f64)
    (local.set $maxd (f64.const 0))
    (local.set $i (i32.add (local.get $start) (i32.const 1)))
    (block $done
      (loop $scan
        (br_if $done (i32.ge_s (local.get $i) (local.get $end)))
        (local.set $d (call $dist (local.get $i) (local.get $start) (local.get $end)))
        (if (f64.gt (local.get $d) (local.get $maxd))
          (then
            (local.set $maxd (local.get $d))
            (local.set $index (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    (if (f64.gt (local.get $maxd) (f64.const 1))
      (then
        (call $simplify (local.get $start) (local.get $index))
        ;; drop the duplicate middle point
        (global.set $n (i32.sub (global.get $n) (i32.const 1)))
        (call $simplify (local.get $index) (local.get $end)))
      (else
        (i32.store (i32.add (i32.const 1200) (i32.shl (global.get $n) (i32.const 2))) (local.get $start))
        (i32.store (i32.add (i32.const 1200) (i32.shl (i32.add (global.get $n) (i32.const 1)) (i32.const 2))) (local.get $end))
        (global.set $n (i32.add (global.get $n) (i32.const 2))))))

  (func $main (export "_start") (local $k i32) (local $idx i32)
    ;; (0,0) (1,0.1) (2,-0.1) (3,5) (4,6) (5,7) (6,8.1) (7,9) (8,9) (9,9)
    (call $setpt (i32.const 0) (f64.const 0) (f64.const 0))
    (call $setpt (i32.const 1) (f64.const 1) (f64.const 0.1))
    (call $setpt (i32.const 2) (f64.const 2) (f64.const -0.1))
    (call $setpt (i32.const 3) (f64.const 3) (f64.const 5))
    (call $setpt (i32.const 4) (f64.const 4) (f64.const 6))
    (call $setpt (i32.const 5) (f64.const 5) (f64.const 7))
    (call $setpt (i32.const 6) (f64.const 6) (f64.const 8.1))
    (call $setpt (i32.const 7) (f64.const 7) (f64.const 9))
    (call $setpt (i32.const 8) (f64.const 8) (f64.const 9))
    (call $setpt (i32.const 9) (f64.const 9) (f64.const 9))
    (call $simplify (i32.const 0) (i32.const 9))
    (call $put_str (i32.const 100) (i32.const 12))
    (loop $each
      (if (i32.lt_s (local.get $k) (global.get $n))
        (then
          (if (i32.gt_s (local.get $k) (i32.const 0))
            (then (call $put_str (i32.const 112) (i32.const 2))))
          (local.set $idx (i32.load (i32.add (i32.const 1200) (i32.shl (local.get $k) (i32.const 2)))))
          (call $put_str (i32.const 114) (i32.const 1))
          (call $put_num (call $x (local.get $idx)))
          (call $put_str (i32.const 112) (i32.const 2))
          (call $put_num (call $y (local.get $idx)))
          (call $put_str (i32.const 115) (i32.const 1))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $each))))
    (call $put_str (i32.const 115) (i32.const 2))
    (call $flush)))
