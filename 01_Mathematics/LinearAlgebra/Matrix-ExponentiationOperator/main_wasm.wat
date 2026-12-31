;; Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 scratch for int->text, 128.. accumulator (2x2 i32),
  ;; 144.. m, 160.. temporary product, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  ;; m = [[3, 2], [2, 1]]
  (data (i32.const 144) "\03\00\00\00" "\02\00\00\00" "\02\00\00\00" "\01\00\00\00")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print $v right-aligned in $width columns
  (func $put_int_w (param $v i32) (param $width i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (local.set $width (i32.sub (local.get $width) (i32.sub (i32.const 64) (local.get $p))))
    (block $padded
      (loop $pad
        (br_if $padded (i32.le_s (local.get $width) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $width (i32.sub (local.get $width) (i32.const 1)))
        (br $pad)))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; cell address of row $r, column $c in the 2x2 matrix at $base
  (func $cell (param $base i32) (param $r i32) (param $c i32) (result i32)
    (i32.add (local.get $base)
      (i32.shl (i32.add (i32.shl (local.get $r) (i32.const 1)) (local.get $c)) (i32.const 2))))

  ;; dst = a * b for 2x2 matrices
  (func $matrix_mul (param $dst i32) (param $a i32) (param $b i32)
    (local $r i32) (local $c i32) (local $k i32) (local $sum i32)
    (local.set $r (i32.const 0))
    (loop $rows
      (local.set $c (i32.const 0))
      (loop $cols
        (local.set $sum (i32.const 0))
        (local.set $k (i32.const 0))
        (loop $inner
          (local.set $sum
            (i32.add (local.get $sum)
              (i32.mul
                (i32.load (call $cell (local.get $a) (local.get $r) (local.get $k)))
                (i32.load (call $cell (local.get $b) (local.get $k) (local.get $c))))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $inner (i32.lt_u (local.get $k) (i32.const 2))))
        (i32.store (call $cell (local.get $dst) (local.get $r) (local.get $c)) (local.get $sum))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cols (i32.lt_u (local.get $c) (i32.const 2))))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rows (i32.lt_u (local.get $r) (i32.const 2)))))

  ;; accumulator = m ^ $pow by repeated multiplication, starting from the identity
  (func $matrix_exp (param $pow i32) (local $i i32) (local $j i32)
    (i32.store (i32.const 128) (i32.const 1))
    (i32.store (i32.const 132) (i32.const 0))
    (i32.store (i32.const 136) (i32.const 0))
    (i32.store (i32.const 140) (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $pow)))
        (call $matrix_mul (i32.const 160) (i32.const 128) (i32.const 144))
        (local.set $j (i32.const 0))
        (loop $copy
          (i32.store (i32.add (i32.const 128) (i32.shl (local.get $j) (i32.const 2)))
            (i32.load (i32.add (i32.const 160) (i32.shl (local.get $j) (i32.const 2)))))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br_if $copy (i32.lt_u (local.get $j) (i32.const 4))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; print the accumulator as a table: width-5 cells separated by one space
  (func $print_table (local $r i32) (local $c i32)
    (loop $rows
      (local.set $c (i32.const 0))
      (loop $cols
        (if (local.get $c) (then (call $putc (i32.const 32))))
        (call $put_int_w
          (i32.load (call $cell (i32.const 128) (local.get $r) (local.get $c)))
          (i32.const 5))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cols (i32.lt_u (local.get $c) (i32.const 2))))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rows (i32.lt_u (local.get $r) (i32.const 2)))))

  (func (export "_start") (local $i i32)
    (loop $powers
      (call $putc (i32.const 10))
      (call $put_int_w (local.get $i) (i32.const 0))
      (call $putc (i32.const 58))
      (call $putc (i32.const 10))
      (call $matrix_exp (local.get $i))
      (call $print_table)
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $powers (i32.le_u (local.get $i) (i32.const 10))))
    (call $flush)))
