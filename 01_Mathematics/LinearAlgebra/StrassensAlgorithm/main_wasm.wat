;; Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; A matrix is a square block in a bump-allocated heap: i32 side n at offset 0, then n*n f64 values from offset 8.
;; Nothing is freed (the whole run needs a few KB). The matrices print like main_py.py (whole numbers after rounding).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   128..    text: "Naive matrix multiplication:\n" (29 bytes), 192.. "Strassen's matrix multiplication:\n" (34),
  ;;            256, 272, 288: the labels "  a * b = ", "  c * d = ", "  e * f = " (10 bytes each)
  ;;   4096..   output buffer (flushed once at the end)
  ;;   16384..  matrix heap
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 16384))

  (data (i32.const 128) "Naive matrix multiplication:\0a")
  (data (i32.const 192) "Strassen's matrix multiplication:\0a")
  (data (i32.const 256) "  a * b = ")
  (data (i32.const 272) "  c * d = ")
  (data (i32.const 288) "  e * f = ")
  (data (i32.const 304) ", ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- matrices ----
  (func $mat_new (param $n i32) (result i32) (local $p i32)
    (local.set $p (global.get $heap))
    (i32.store (local.get $p) (local.get $n))
    (global.set $heap
      (i32.add (local.get $p)
        (i32.add (i32.const 8) (i32.shl (i32.mul (local.get $n) (local.get $n)) (i32.const 3)))))
    (local.get $p))

  (func $side (param $m i32) (result i32)
    (i32.load (local.get $m)))

  ;; address of element k (row-major index) of m
  (func $elem (param $m i32) (param $k i32) (result i32)
    (i32.add (i32.add (local.get $m) (i32.const 8)) (i32.shl (local.get $k) (i32.const 3))))

  (func $get (param $m i32) (param $i i32) (param $j i32) (result f64)
    (f64.load (call $elem (local.get $m)
      (i32.add (i32.mul (local.get $i) (call $side (local.get $m))) (local.get $j)))))

  (func $put (param $m i32) (param $i i32) (param $j i32) (param $v f64)
    (f64.store (call $elem (local.get $m)
      (i32.add (i32.mul (local.get $i) (call $side (local.get $m))) (local.get $j)))
      (local.get $v)))

  (func $fill2 (param $m i32)
      (param $v0 f64) (param $v1 f64) (param $v2 f64) (param $v3 f64) (result i32)
    (f64.store offset=8 (local.get $m) (local.get $v0))
    (f64.store offset=16 (local.get $m) (local.get $v1))
    (f64.store offset=24 (local.get $m) (local.get $v2))
    (f64.store offset=32 (local.get $m) (local.get $v3))
    (local.get $m))

  (func $fill4 (param $m i32)
      (param $v0 f64) (param $v1 f64) (param $v2 f64) (param $v3 f64)
      (param $v4 f64) (param $v5 f64) (param $v6 f64) (param $v7 f64)
      (param $v8 f64) (param $v9 f64) (param $v10 f64) (param $v11 f64)
      (param $v12 f64) (param $v13 f64) (param $v14 f64) (param $v15 f64) (result i32)
    (f64.store offset=8 (local.get $m) (local.get $v0))
    (f64.store offset=16 (local.get $m) (local.get $v1))
    (f64.store offset=24 (local.get $m) (local.get $v2))
    (f64.store offset=32 (local.get $m) (local.get $v3))
    (f64.store offset=40 (local.get $m) (local.get $v4))
    (f64.store offset=48 (local.get $m) (local.get $v5))
    (f64.store offset=56 (local.get $m) (local.get $v6))
    (f64.store offset=64 (local.get $m) (local.get $v7))
    (f64.store offset=72 (local.get $m) (local.get $v8))
    (f64.store offset=80 (local.get $m) (local.get $v9))
    (f64.store offset=88 (local.get $m) (local.get $v10))
    (f64.store offset=96 (local.get $m) (local.get $v11))
    (f64.store offset=104 (local.get $m) (local.get $v12))
    (f64.store offset=112 (local.get $m) (local.get $v13))
    (f64.store offset=120 (local.get $m) (local.get $v14))
    (f64.store offset=128 (local.get $m) (local.get $v15))
    (local.get $m))

  (func $add (param $a i32) (param $b i32) (result i32) (local $c i32) (local $k i32) (local $cnt i32)
    (local.set $c (call $mat_new (call $side (local.get $a))))
    (local.set $cnt (i32.mul (call $side (local.get $a)) (call $side (local.get $a))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $cnt)))
        (f64.store (call $elem (local.get $c) (local.get $k))
          (f64.add (f64.load (call $elem (local.get $a) (local.get $k)))
                   (f64.load (call $elem (local.get $b) (local.get $k)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (local.get $c))

  (func $sub (param $a i32) (param $b i32) (result i32) (local $c i32) (local $k i32) (local $cnt i32)
    (local.set $c (call $mat_new (call $side (local.get $a))))
    (local.set $cnt (i32.mul (call $side (local.get $a)) (call $side (local.get $a))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $cnt)))
        (f64.store (call $elem (local.get $c) (local.get $k))
          (f64.sub (f64.load (call $elem (local.get $a) (local.get $k)))
                   (f64.load (call $elem (local.get $b) (local.get $k)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (local.get $c))

  ;; naive multiplication
  (func $mul (param $a i32) (param $b i32) (result i32)
      (local $c i32) (local $n i32) (local $i i32) (local $j i32) (local $k i32) (local $sum f64)
    (local.set $n (call $side (local.get $a)))
    (local.set $c (call $mat_new (local.get $n)))
    (local.set $i (i32.const 0))
    (block $di
      (loop $li
        (br_if $di (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_u (local.get $j) (local.get $n)))
            (local.set $sum (f64.const 0))
            (local.set $k (i32.const 0))
            (block $dk
              (loop $lk
                (br_if $dk (i32.ge_u (local.get $k) (local.get $n)))
                (local.set $sum
                  (f64.add (local.get $sum)
                    (f64.mul (call $get (local.get $a) (local.get $i) (local.get $k))
                             (call $get (local.get $b) (local.get $k) (local.get $j)))))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $lk)))
            (call $put (local.get $c) (local.get $i) (local.get $j) (local.get $sum))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
    (local.get $c))

  ;; quarter k (0..3: top-left, top-right, bottom-left, bottom-right) of a square matrix
  (func $quarter (param $m i32) (param $k i32) (result i32)
      (local $h i32) (local $r0 i32) (local $c0 i32) (local $q i32) (local $i i32) (local $j i32)
    (local.set $h (i32.shr_u (call $side (local.get $m)) (i32.const 1)))
    (local.set $r0 (i32.mul (i32.shr_u (local.get $k) (i32.const 1)) (local.get $h)))
    (local.set $c0 (i32.mul (i32.and (local.get $k) (i32.const 1)) (local.get $h)))
    (local.set $q (call $mat_new (local.get $h)))
    (block $di
      (loop $li
        (br_if $di (i32.ge_u (local.get $i) (local.get $h)))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_u (local.get $j) (local.get $h)))
            (call $put (local.get $q) (local.get $i) (local.get $j)
              (call $get (local.get $m) (i32.add (local.get $r0) (local.get $i)) (i32.add (local.get $c0) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
    (local.get $q))

  ;; copy the h x h matrix q into m with its top-left corner at row r0, column c0
  (func $place (param $m i32) (param $q i32) (param $r0 i32) (param $c0 i32)
      (local $h i32) (local $i i32) (local $j i32)
    (local.set $h (call $side (local.get $q)))
    (block $di
      (loop $li
        (br_if $di (i32.ge_u (local.get $i) (local.get $h)))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_u (local.get $j) (local.get $h)))
            (call $put (local.get $m) (i32.add (local.get $r0) (local.get $i)) (i32.add (local.get $c0) (local.get $j))
              (call $get (local.get $q) (local.get $i) (local.get $j)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  (func $from_quarters (param $q0 i32) (param $q1 i32) (param $q2 i32) (param $q3 i32) (result i32)
      (local $h i32) (local $m i32)
    (local.set $h (call $side (local.get $q0)))
    (local.set $m (call $mat_new (i32.shl (local.get $h) (i32.const 1))))
    (call $place (local.get $m) (local.get $q0) (i32.const 0) (i32.const 0))
    (call $place (local.get $m) (local.get $q1) (i32.const 0) (local.get $h))
    (call $place (local.get $m) (local.get $q2) (local.get $h) (i32.const 0))
    (call $place (local.get $m) (local.get $q3) (local.get $h) (local.get $h))
    (local.get $m))

  (func $strassen (param $a i32) (param $b i32) (result i32)
      (local $n i32)
      (local $qa0 i32) (local $qa1 i32) (local $qa2 i32) (local $qa3 i32)
      (local $qb0 i32) (local $qb1 i32) (local $qb2 i32) (local $qb3 i32)
      (local $p1 i32) (local $p2 i32) (local $p3 i32) (local $p4 i32)
      (local $p5 i32) (local $p6 i32) (local $p7 i32)
    (local.set $n (call $side (local.get $a)))
    ;; the size must be a power of two (and the same for b)
    (if (i32.or (i32.eqz (local.get $n))
          (i32.or (i32.and (local.get $n) (i32.sub (local.get $n) (i32.const 1)))
                  (i32.ne (local.get $n) (call $side (local.get $b)))))
      (then unreachable))
    (if (i32.eq (local.get $n) (i32.const 1))
      (then (return (call $mul (local.get $a) (local.get $b)))))

    (local.set $qa0 (call $quarter (local.get $a) (i32.const 0)))
    (local.set $qa1 (call $quarter (local.get $a) (i32.const 1)))
    (local.set $qa2 (call $quarter (local.get $a) (i32.const 2)))
    (local.set $qa3 (call $quarter (local.get $a) (i32.const 3)))
    (local.set $qb0 (call $quarter (local.get $b) (i32.const 0)))
    (local.set $qb1 (call $quarter (local.get $b) (i32.const 1)))
    (local.set $qb2 (call $quarter (local.get $b) (i32.const 2)))
    (local.set $qb3 (call $quarter (local.get $b) (i32.const 3)))

    ;; p1 = (a1 - a3)(b2 + b3)   p2 = (a0 + a3)(b0 + b3)   p3 = (a0 - a2)(b0 + b1)   p4 = (a0 + a1) b3
    ;; p5 = a0 (b1 - b3)         p6 = a3 (b2 - b0)         p7 = (a2 + a3) b0
    (local.set $p1 (call $strassen (call $sub (local.get $qa1) (local.get $qa3)) (call $add (local.get $qb2) (local.get $qb3))))
    (local.set $p2 (call $strassen (call $add (local.get $qa0) (local.get $qa3)) (call $add (local.get $qb0) (local.get $qb3))))
    (local.set $p3 (call $strassen (call $sub (local.get $qa0) (local.get $qa2)) (call $add (local.get $qb0) (local.get $qb1))))
    (local.set $p4 (call $strassen (call $add (local.get $qa0) (local.get $qa1)) (local.get $qb3)))
    (local.set $p5 (call $strassen (local.get $qa0) (call $sub (local.get $qb1) (local.get $qb3))))
    (local.set $p6 (call $strassen (local.get $qa3) (call $sub (local.get $qb2) (local.get $qb0))))
    (local.set $p7 (call $strassen (call $add (local.get $qa2) (local.get $qa3)) (local.get $qb0)))

    ;; q0 = p1 + p2 - p4 + p6   q1 = p4 + p5   q2 = p6 + p7   q3 = p2 - p3 + p5 - p7
    (call $from_quarters
      (call $add (call $sub (call $add (local.get $p1) (local.get $p2)) (local.get $p4)) (local.get $p6))
      (call $add (local.get $p4) (local.get $p5))
      (call $add (local.get $p6) (local.get $p7))
      (call $sub (call $add (call $sub (local.get $p2) (local.get $p3)) (local.get $p5)) (local.get $p7))))

  ;; prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number
  (func $print_matrix (param $m i32) (local $n i32) (local $i i32) (local $j i32)
    (local.set $n (call $side (local.get $m)))
    (call $putc (i32.const 91)) ;; '['
    (block $di
      (loop $li
        (br_if $di (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $put_str (i32.const 304) (i32.const 2))))
        (call $putc (i32.const 91))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_u (local.get $j) (local.get $n)))
            (if (i32.gt_u (local.get $j) (i32.const 0))
              (then (call $put_str (i32.const 304) (i32.const 2))))
            (call $put_int
              (i32.wrap_i64
                (i64.trunc_f64_s
                  (f64.nearest (call $get (local.get $m) (local.get $i) (local.get $j))))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (call $putc (i32.const 93)) ;; ']'
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10)))

  (func $show (param $label i32) (param $m i32)
    (call $put_str (local.get $label) (i32.const 10))
    (call $print_matrix (local.get $m)))

  (func (export "_start")
      (local $a i32) (local $b i32) (local $c i32) (local $d i32) (local $e i32) (local $f i32)
    (local.set $a (call $fill2 (call $mat_new (i32.const 2))
      (f64.const 1) (f64.const 2) (f64.const 3) (f64.const 4)))
    (local.set $b (call $fill2 (call $mat_new (i32.const 2))
      (f64.const 5) (f64.const 6) (f64.const 7) (f64.const 8)))
    (local.set $c (call $fill4 (call $mat_new (i32.const 4))
      (f64.const 1) (f64.const 1) (f64.const 1) (f64.const 1)
      (f64.const 2) (f64.const 4) (f64.const 8) (f64.const 16)
      (f64.const 3) (f64.const 9) (f64.const 27) (f64.const 81)
      (f64.const 4) (f64.const 16) (f64.const 64) (f64.const 256)))
    (local.set $d (call $fill4 (call $mat_new (i32.const 4))
      (f64.const 4) (f64.const -3) (f64.div (f64.const 4) (f64.const 3)) (f64.div (f64.const -1) (f64.const 4))
      (f64.div (f64.const -13) (f64.const 3)) (f64.div (f64.const 19) (f64.const 4))
      (f64.div (f64.const -7) (f64.const 3)) (f64.div (f64.const 11) (f64.const 24))
      (f64.div (f64.const 3) (f64.const 2)) (f64.const -2)
      (f64.div (f64.const 7) (f64.const 6)) (f64.div (f64.const -1) (f64.const 4))
      (f64.div (f64.const -1) (f64.const 6)) (f64.div (f64.const 1) (f64.const 4))
      (f64.div (f64.const -1) (f64.const 6)) (f64.div (f64.const 1) (f64.const 24))))
    (local.set $e (call $fill4 (call $mat_new (i32.const 4))
      (f64.const 1) (f64.const 2) (f64.const 3) (f64.const 4)
      (f64.const 5) (f64.const 6) (f64.const 7) (f64.const 8)
      (f64.const 9) (f64.const 10) (f64.const 11) (f64.const 12)
      (f64.const 13) (f64.const 14) (f64.const 15) (f64.const 16)))
    (local.set $f (call $fill4 (call $mat_new (i32.const 4))
      (f64.const 1) (f64.const 0) (f64.const 0) (f64.const 0)
      (f64.const 0) (f64.const 1) (f64.const 0) (f64.const 0)
      (f64.const 0) (f64.const 0) (f64.const 1) (f64.const 0)
      (f64.const 0) (f64.const 0) (f64.const 0) (f64.const 1)))

    (call $put_str (i32.const 128) (i32.const 29))
    (call $show (i32.const 256) (call $mul (local.get $a) (local.get $b)))
    (call $show (i32.const 272) (call $mul (local.get $c) (local.get $d)))
    (call $show (i32.const 288) (call $mul (local.get $e) (local.get $f)))
    (call $put_str (i32.const 192) (i32.const 34))
    (call $show (i32.const 256) (call $strassen (local.get $a) (local.get $b)))
    (call $show (i32.const 272) (call $strassen (local.get $c) (local.get $d)))
    (call $show (i32.const 288) (call $strassen (local.get $e) (local.get $f)))
    (call $flush)))
