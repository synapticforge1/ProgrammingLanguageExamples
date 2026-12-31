;; Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
;; Transliterated from main_rs.rs (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (f64 matrices in row-major order):
  ;;   0..7    iovec for fd_write      8..11   bytes-written result
  ;;   192..   weight, the y matrix (15 x 1)
  ;;   512..   X (15 x 3)              1024..  X' (3 x 15)
  ;;   1536..  X'X (3 x 3)             1664..  augmented matrix [X'X | I] (3 x 6)
  ;;   1856..  inverse (3 x 3)         2048..  inverse times X' (3 x 15)
  ;;   2560..  result (3 x 1)          4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; unsigned decimal, at least $width digits
  (func $put_u (param $v i32) (param $width i32)
    (if (i32.or (i32.ge_u (local.get $v) (i32.const 10)) (i32.gt_s (local.get $width) (i32.const 1)))
      (then (call $put_u (i32.div_u (local.get $v) (i32.const 10)) (i32.sub (local.get $width) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  ;; Note (WebAssembly): there is no float-to-text conversion, so the 4 decimals are cut from the value times 10^4,
  ;; rounded to a whole number (|x| below 400000).
  (func $fixed4 (param $x f64)
    (local $v i32)
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45))))
    (local.set $v (i32.trunc_f64_u
      (f64.add (f64.mul (f64.abs (local.get $x)) (f64.const 10000)) (f64.const 0.5))))
    (call $put_u (i32.div_u (local.get $v) (i32.const 10000)) (i32.const 1))
    (call $putc (i32.const 46))
    (call $put_u (i32.rem_u (local.get $v) (i32.const 10000)) (i32.const 4)))

  ;; ---- matrices ----
  ;; address of element (i, j) of the matrix at $m with $cols columns
  (func $at (param $m i32) (param $cols i32) (param $i i32) (param $j i32) (result i32)
    (i32.add (local.get $m)
      (i32.shl (i32.add (i32.mul (local.get $i) (local.get $cols)) (local.get $j)) (i32.const 3))))

  (func $transpose (param $m i32) (param $rows i32) (param $cols i32) (param $result i32)
    (local $i i32) (local $j i32)
    (loop $il
      (local.set $j (i32.const 0))
      (loop $jl
        (f64.store (call $at (local.get $result) (local.get $rows) (local.get $j) (local.get $i))
          (f64.load (call $at (local.get $m) (local.get $cols) (local.get $i) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl (i32.lt_s (local.get $j) (local.get $cols))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il (i32.lt_s (local.get $i) (local.get $rows)))))

  ;; a (a_rows x a_cols) times b (a_cols x b_cols)
  (func $matrix_multiply (param $a i32) (param $b i32) (param $result i32)
    (param $a_rows i32) (param $a_cols i32) (param $b_cols i32)
    (local $i i32) (local $j i32) (local $k i32) (local $sum f64)
    (loop $il
      (local.set $j (i32.const 0))
      (loop $jl
        (local.set $sum (f64.const 0))
        (local.set $k (i32.const 0))
        (loop $kl
          (local.set $sum (f64.add (local.get $sum) (f64.mul
            (f64.load (call $at (local.get $a) (local.get $a_cols) (local.get $i) (local.get $k)))
            (f64.load (call $at (local.get $b) (local.get $b_cols) (local.get $k) (local.get $j))))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $kl (i32.lt_s (local.get $k) (local.get $a_cols))))
        (f64.store (call $at (local.get $result) (local.get $b_cols) (local.get $i) (local.get $j)) (local.get $sum))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl (i32.lt_s (local.get $j) (local.get $b_cols))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il (i32.lt_s (local.get $i) (local.get $a_rows)))))

  ;; element (i, j) of the augmented matrix
  (func $get (param $i i32) (param $j i32) (result f64)
    (f64.load (call $at (i32.const 1664) (i32.const 6) (local.get $i) (local.get $j))))
  (func $set (param $i i32) (param $j i32) (param $v f64)
    (f64.store (call $at (i32.const 1664) (i32.const 6) (local.get $i) (local.get $j)) (local.get $v)))

  ;; augmented row $r -= augmented[r][p] / augmented[p][p] * augmented row $p, from column p on
  (func $eliminate (param $r i32) (param $p i32)
    (local $j i32) (local $factor f64)
    (local.set $factor (f64.div (call $get (local.get $r) (local.get $p)) (call $get (local.get $p) (local.get $p))))
    (local.set $j (local.get $p))
    (loop $jl
      (call $set (local.get $r) (local.get $j) (f64.sub (call $get (local.get $r) (local.get $j))
        (f64.mul (local.get $factor) (call $get (local.get $p) (local.get $j)))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $jl (i32.lt_s (local.get $j) (i32.const 6)))))

  ;; inverse of the 3 x 3 matrix at $m
  (func $inverse (param $m i32) (param $result i32)
    (local $i i32) (local $j i32) (local $k i32) (local $max_row i32) (local $t f64)
    (loop $il
      (local.set $j (i32.const 0))
      (loop $jl
        (call $set (local.get $i) (local.get $j)
          (f64.load (call $at (local.get $m) (i32.const 3) (local.get $i) (local.get $j))))
        (call $set (local.get $i) (i32.add (local.get $j) (i32.const 3))
          (select (f64.const 1) (f64.const 0) (i32.eq (local.get $i) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl (i32.lt_s (local.get $j) (i32.const 3))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il (i32.lt_s (local.get $i) (i32.const 3))))

    ;; Gaussian elimination
    (local.set $i (i32.const 0))
    (loop $il
      ;; the row at or below i with the largest value in column i
      (local.set $max_row (local.get $i))
      (local.set $k (i32.add (local.get $i) (i32.const 1)))
      (block $found
        (loop $kl
          (br_if $found (i32.ge_s (local.get $k) (i32.const 3)))
          (if (f64.gt (f64.abs (call $get (local.get $k) (local.get $i)))
                      (f64.abs (call $get (local.get $max_row) (local.get $i))))
            (then (local.set $max_row (local.get $k))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $kl)))
      ;; swap rows i and max_row
      (local.set $j (i32.const 0))
      (loop $jl
        (local.set $t (call $get (local.get $i) (local.get $j)))
        (call $set (local.get $i) (local.get $j) (call $get (local.get $max_row) (local.get $j)))
        (call $set (local.get $max_row) (local.get $j) (local.get $t))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl (i32.lt_s (local.get $j) (i32.const 6))))
      ;; clear column i below the pivot
      (local.set $k (i32.add (local.get $i) (i32.const 1)))
      (block $cleared
        (loop $kl
          (br_if $cleared (i32.ge_s (local.get $k) (i32.const 3)))
          (call $eliminate (local.get $k) (local.get $i))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $kl)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il (i32.lt_s (local.get $i) (i32.const 3))))

    ;; Back substitution
    (local.set $i (i32.const 2))
    (loop $il
      (local.set $k (i32.sub (local.get $i) (i32.const 1)))
      (block $cleared
        (loop $kl
          (br_if $cleared (i32.lt_s (local.get $k) (i32.const 0)))
          (call $eliminate (local.get $k) (local.get $i))
          (local.set $k (i32.sub (local.get $k) (i32.const 1)))
          (br $kl)))
      ;; the right half of row i divided by the pivot is row i of the inverse
      (local.set $j (i32.const 0))
      (loop $jl
        (f64.store (call $at (local.get $result) (i32.const 3) (local.get $i) (local.get $j))
          (f64.div (call $get (local.get $i) (i32.add (local.get $j) (i32.const 3)))
                   (call $get (local.get $i) (local.get $i))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl (i32.lt_s (local.get $j) (i32.const 3))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $il (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; ---- data ----
  (global $n (mut i32) (i32.const 0))
  (func $add (param $h f64) (param $w f64)
    (local $row i32)
    (f64.store (i32.add (i32.const 192) (i32.shl (global.get $n) (i32.const 3))) (local.get $w))
    ;; X matrix: 1.0, h, h^2
    (local.set $row (call $at (i32.const 512) (i32.const 3) (global.get $n) (i32.const 0)))
    (f64.store (local.get $row) (f64.const 1))
    (f64.store offset=8 (local.get $row) (local.get $h))
    (f64.store offset=16 (local.get $row) (f64.mul (local.get $h) (local.get $h)))
    (global.set $n (i32.add (global.get $n) (i32.const 1))))

  (func (export "_start")
    ;; height and weight
    (call $add (f64.const 1.47) (f64.const 52.21))
    (call $add (f64.const 1.50) (f64.const 53.12))
    (call $add (f64.const 1.52) (f64.const 54.48))
    (call $add (f64.const 1.55) (f64.const 55.84))
    (call $add (f64.const 1.57) (f64.const 57.20))
    (call $add (f64.const 1.60) (f64.const 58.57))
    (call $add (f64.const 1.63) (f64.const 59.93))
    (call $add (f64.const 1.65) (f64.const 61.29))
    (call $add (f64.const 1.68) (f64.const 63.11))
    (call $add (f64.const 1.70) (f64.const 64.47))
    (call $add (f64.const 1.73) (f64.const 66.28))
    (call $add (f64.const 1.75) (f64.const 68.10))
    (call $add (f64.const 1.78) (f64.const 69.92))
    (call $add (f64.const 1.80) (f64.const 72.19))
    (call $add (f64.const 1.83) (f64.const 74.46))

    (call $transpose (i32.const 512) (i32.const 15) (i32.const 3) (i32.const 1024))
    (call $matrix_multiply (i32.const 1024) (i32.const 512) (i32.const 1536) (i32.const 3) (i32.const 15) (i32.const 3))
    (call $inverse (i32.const 1536) (i32.const 1856))
    (call $matrix_multiply (i32.const 1856) (i32.const 1024) (i32.const 2048) (i32.const 3) (i32.const 3) (i32.const 15))
    (call $matrix_multiply (i32.const 2048) (i32.const 192) (i32.const 2560) (i32.const 3) (i32.const 15) (i32.const 1))

    (call $putc (i32.const 91))
    (call $fixed4 (f64.load (i32.const 2560)))
    (call $putc (i32.const 32))
    (call $fixed4 (f64.load (i32.const 2568)))
    (call $putc (i32.const 32))
    (call $fixed4 (f64.load (i32.const 2576)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10))
    (call $flush))
)
