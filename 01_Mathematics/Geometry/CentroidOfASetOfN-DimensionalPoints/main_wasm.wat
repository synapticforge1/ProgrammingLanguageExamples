;; Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no float printer, so $put_f64 finds the fewest decimals p for which round(x * 10^p) / 10^p is x again (the
;; division is correctly rounded, so that is Python's shortest repr for these small values) and prints it, ".0" on a whole number.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        4096..  output buffer (flushed once at the end)
  ;;   8192..   the current set's points (n points of d f64, one after the other)      12288..  the centroid
  (data (i32.const 64) ", ")               ;; 64, 2 bytes
  (data (i32.const 66) " => Centroid: ")    ;; 66, 14 bytes
  (global $out (mut i32) (i32.const 4096))
  (global $pp (mut i32) (i32.const 8192))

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

  ;; decimal digits of a non-negative integer
  (func $put_i64 (param $v i64)
    (if (i64.ge_u (local.get $v) (i64.const 10))
      (then (call $put_i64 (i64.div_u (local.get $v) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10))))))

  (func $put_f64 (param $x f64)
    (local $m f64) (local $k f64) (local $p i32) (local $ki i64) (local $mi i64) (local $f i64) (local $q i64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (local.set $m (f64.const 1))
    (block $found
      (loop $try
        (local.set $k (f64.nearest (f64.mul (local.get $x) (local.get $m))))
        (br_if $found (f64.eq (f64.div (local.get $k) (local.get $m)) (local.get $x)))
        (local.set $m (f64.mul (local.get $m) (f64.const 10)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br_if $try (i32.le_s (local.get $p) (i32.const 15)))))
    (local.set $ki (i64.trunc_f64_u (local.get $k)))
    (local.set $mi (i64.trunc_f64_u (local.get $m)))
    (call $put_i64 (i64.div_u (local.get $ki) (local.get $mi)))
    (call $putc (i32.const 46))
    (if (i32.eqz (local.get $p))
      (then (call $putc (i32.const 48)))
      (else
        (local.set $f (i64.rem_u (local.get $ki) (local.get $mi)))
        (local.set $q (i64.div_u (local.get $mi) (i64.const 10)))
        (loop $digits
          (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $f) (local.get $q)) (i64.const 10)))))
          (local.set $q (i64.div_u (local.get $q) (i64.const 10)))
          (br_if $digits (i64.gt_u (local.get $q) (i64.const 0)))))))

  ;; "{a, b, c}" for d values starting at address $addr
  (func $braces (param $addr i32) (param $d i32)
    (local $j i32)
    (call $putc (i32.const 123))
    (loop $vals
      (if (i32.gt_s (local.get $j) (i32.const 0)) (then (call $puts (i32.const 64) (i32.const 2))))
      (call $put_f64 (f64.load (i32.add (local.get $addr) (i32.mul (local.get $j) (i32.const 8)))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $vals (i32.lt_s (local.get $j) (local.get $d))))
    (call $putc (i32.const 125)))

  (func $push (param $v f64)
    (f64.store (global.get $pp) (local.get $v))
    (global.set $pp (i32.add (global.get $pp) (i32.const 8))))

  ;; centroid of the n points of d values just pushed, then one output line
  (func $show (param $n i32) (param $d i32)
    (local $i i32) (local $j i32) (local $s f64)
    (loop $cols
      (local.set $s (f64.const 0))
      (local.set $i (i32.const 0))
      (loop $rows
        (local.set $s (f64.add (local.get $s)
          (f64.load (i32.add (i32.const 8192)
            (i32.mul (i32.add (i32.mul (local.get $i) (local.get $d)) (local.get $j)) (i32.const 8))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $rows (i32.lt_s (local.get $i) (local.get $n))))
      (f64.store (i32.add (i32.const 12288) (i32.mul (local.get $j) (i32.const 8)))
        (f64.div (local.get $s) (f64.convert_i32_s (local.get $n))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $cols (i32.lt_s (local.get $j) (local.get $d))))
    (call $putc (i32.const 123))
    (local.set $i (i32.const 0))
    (loop $pts
      (if (i32.gt_s (local.get $i) (i32.const 0)) (then (call $puts (i32.const 64) (i32.const 2))))
      (call $braces (i32.add (i32.const 8192) (i32.mul (i32.mul (local.get $i) (local.get $d)) (i32.const 8))) (local.get $d))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pts (i32.lt_s (local.get $i) (local.get $n))))
    (call $putc (i32.const 125))
    (call $puts (i32.const 66) (i32.const 14))
    (call $braces (i32.const 12288) (local.get $d))
    (call $putc (i32.const 10))
    (global.set $pp (i32.const 8192)))

  (func (export "_start")
    ;; {1}, {2}, {3}
    (call $push (f64.const 1)) (call $push (f64.const 2)) (call $push (f64.const 3))
    (call $show (i32.const 3) (i32.const 1))
    ;; {8, 2}, {0, 0}
    (call $push (f64.const 8)) (call $push (f64.const 2)) (call $push (f64.const 0)) (call $push (f64.const 0))
    (call $show (i32.const 2) (i32.const 2))
    ;; {5, 5, 0}, {10, 10, 0}
    (call $push (f64.const 5)) (call $push (f64.const 5)) (call $push (f64.const 0))
    (call $push (f64.const 10)) (call $push (f64.const 10)) (call $push (f64.const 0))
    (call $show (i32.const 2) (i32.const 3))
    ;; {1, 3.1, 6.5}, {-2, -5, 3.4}, {-7, -4, 9}, {2, 0, 3}
    (call $push (f64.const 1)) (call $push (f64.const 3.1)) (call $push (f64.const 6.5))
    (call $push (f64.const -2)) (call $push (f64.const -5)) (call $push (f64.const 3.4))
    (call $push (f64.const -7)) (call $push (f64.const -4)) (call $push (f64.const 9))
    (call $push (f64.const 2)) (call $push (f64.const 0)) (call $push (f64.const 3))
    (call $show (i32.const 4) (i32.const 3))
    ;; the four unit points of the 5-dimensional space (all but the first axis)
    (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 1))
    (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 1)) (call $push (f64.const 0))
    (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 1)) (call $push (f64.const 0)) (call $push (f64.const 0))
    (call $push (f64.const 0)) (call $push (f64.const 1)) (call $push (f64.const 0)) (call $push (f64.const 0)) (call $push (f64.const 0))
    (call $show (i32.const 4) (i32.const 5))
    (call $flush))
)
