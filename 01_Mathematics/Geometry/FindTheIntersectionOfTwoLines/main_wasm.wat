;; Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Output "(x, y)" with one decimal (the result is exactly 5.0): the value is rounded to tenths and printed as integer, ".", digit.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 64.. output buffer
  (global $len (mut i32) (i32.const 0))

  (data (i32.const 1024) "None\n")

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 64) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  (func $put_int (param $n i64)
    (local $d i64)
    (if (i64.ge_s (local.get $n) (i64.const 10))
      (then (call $put_int (i64.div_s (local.get $n) (i64.const 10)))))
    (local.set $d (i64.rem_s (local.get $n) (i64.const 10)))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (local.get $d)))))

  ;; one decimal, ties away from zero is irrelevant here (exact value)
  (func $put_f1 (param $x f64)
    (local $n i64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (local.set $n (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 10)))))
    (call $put_int (i64.div_s (local.get $n) (i64.const 10)))
    (call $putc (i32.const 46))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_s (local.get $n) (i64.const 10))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 64))
    (i32.store (i32.const 4) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $none
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.const 5))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func (export "_start")
    (local $ax1 f64) (local $ay1 f64) (local $ax2 f64) (local $ay2 f64)
    (local $bx1 f64) (local $by1 f64) (local $bx2 f64) (local $by2 f64)
    (local $d f64) (local $ua f64) (local $ub f64)
    (local.set $ax1 (f64.const 4))  (local.set $ay1 (f64.const 0))
    (local.set $ax2 (f64.const 6))  (local.set $ay2 (f64.const 10))
    (local.set $bx1 (f64.const 0))  (local.set $by1 (f64.const 3))
    (local.set $bx2 (f64.const 10)) (local.set $by2 (f64.const 7))
    ;; d = (By2 - By1) * (Ax2 - Ax1) - (Bx2 - Bx1) * (Ay2 - Ay1)
    (local.set $d
      (f64.sub
        (f64.mul (f64.sub (local.get $by2) (local.get $by1)) (f64.sub (local.get $ax2) (local.get $ax1)))
        (f64.mul (f64.sub (local.get $bx2) (local.get $bx1)) (f64.sub (local.get $ay2) (local.get $ay1)))))
    (if (f64.eq (local.get $d) (f64.const 0)) (then (call $none) (return)))
    ;; uA = ((Bx2 - Bx1) * (Ay1 - By1) - (By2 - By1) * (Ax1 - Bx1)) / d
    (local.set $ua
      (f64.div
        (f64.sub
          (f64.mul (f64.sub (local.get $bx2) (local.get $bx1)) (f64.sub (local.get $ay1) (local.get $by1)))
          (f64.mul (f64.sub (local.get $by2) (local.get $by1)) (f64.sub (local.get $ax1) (local.get $bx1))))
        (local.get $d)))
    ;; uB = ((Ax2 - Ax1) * (Ay1 - By1) - (Ay2 - Ay1) * (Ax1 - Bx1)) / d
    (local.set $ub
      (f64.div
        (f64.sub
          (f64.mul (f64.sub (local.get $ax2) (local.get $ax1)) (f64.sub (local.get $ay1) (local.get $by1)))
          (f64.mul (f64.sub (local.get $ay2) (local.get $ay1)) (f64.sub (local.get $ax1) (local.get $bx1))))
        (local.get $d)))
    (if (i32.eqz (i32.and
          (i32.and (f64.ge (local.get $ua) (f64.const 0)) (f64.le (local.get $ua) (f64.const 1)))
          (i32.and (f64.ge (local.get $ub) (f64.const 0)) (f64.le (local.get $ub) (f64.const 1)))))
      (then (call $none) (return)))
    (call $putc (i32.const 40))
    (call $put_f1 (f64.add (local.get $ax1) (f64.mul (local.get $ua) (f64.sub (local.get $ax2) (local.get $ax1)))))
    (call $putc (i32.const 44))
    (call $putc (i32.const 32))
    (call $put_f1 (f64.add (local.get $ay1) (f64.mul (local.get $ua) (f64.sub (local.get $ay2) (local.get $ay1)))))
    (call $putc (i32.const 41))
    (call $putc (i32.const 10))
    (call $flush))
)
