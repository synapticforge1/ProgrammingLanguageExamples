;; Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The entries are stored as little-endian i32 and multiplied as f64; "%8.2f" is built by hand ($put_f8).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   A (4x3 i32)             1088..  B (3x4 i32)
  ;;   2048..   C (4x4 f64)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; A = -1 1 4 / 6 -4 2 / -3 5 0 / 3 7 -2
  (data (i32.const 1024) "\ff\ff\ff\ff" "\01\00\00\00" "\04\00\00\00" "\06\00\00\00" "\fc\ff\ff\ff" "\02\00\00\00" "\fd\ff\ff\ff" "\05\00\00\00" "\00\00\00\00" "\03\00\00\00" "\07\00\00\00" "\fe\ff\ff\ff")
  ;; B = -1 1 4 8 / 6 9 10 2 / 11 -4 5 -3
  (data (i32.const 1088) "\ff\ff\ff\ff" "\01\00\00\00" "\04\00\00\00" "\08\00\00\00" "\06\00\00\00" "\09\00\00\00" "\0a\00\00\00" "\02\00\00\00" "\0b\00\00\00" "\fc\ff\ff\ff" "\05\00\00\00" "\fd\ff\ff\ff")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; number of decimal digits of a non-negative i32 (at least 1)
  (func $ndigits (param $v i32) (result i32) (local $n i32)
    (local.set $n (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.lt_u (local.get $v) (i32.const 10)))
        (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; write v (non-negative) as exactly $n digits
  (func $put_digits (param $v i32) (param $n i32)
    (if (i32.gt_s (local.get $n) (i32.const 1))
      (then (call $put_digits (i32.div_u (local.get $v) (i32.const 10)) (i32.sub (local.get $n) (i32.const 1)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  ;; printf("%8.2f", x): round to whole hundredths, pad to width 8
  (func $put_f8 (param $x f64) (local $cents i32) (local $neg i32) (local $whole i32) (local $len i32) (local $pad i32)
    (local.set $cents (i32.trunc_f64_s (f64.nearest (f64.mul (f64.abs (local.get $x)) (f64.const 100)))))
    (local.set $neg (i32.and (f64.lt (local.get $x) (f64.const 0)) (i32.ne (local.get $cents) (i32.const 0))))
    (local.set $whole (i32.div_u (local.get $cents) (i32.const 100)))
    (local.set $len (i32.add (call $ndigits (local.get $whole)) (i32.add (i32.const 3) (local.get $neg))))
    (local.set $pad (i32.sub (i32.const 8) (local.get $len)))
    (block $done
      (loop $sp
        (br_if $done (i32.le_s (local.get $pad) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $pad (i32.sub (local.get $pad) (i32.const 1)))
        (br $sp)))
    (if (local.get $neg) (then (call $putc (i32.const 45))))
    (call $put_digits (local.get $whole) (call $ndigits (local.get $whole)))
    (call $putc (i32.const 46))
    (call $put_digits (i32.rem_u (local.get $cents) (i32.const 100)) (i32.const 2)))

  (func $a (param $i i32) (param $k i32) (result f64)
    (f64.convert_i32_s (i32.load (i32.add (i32.const 1024)
      (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 3)) (local.get $k)) (i32.const 2))))))

  (func $b (param $k i32) (param $j i32) (result f64)
    (f64.convert_i32_s (i32.load (i32.add (i32.const 1088)
      (i32.shl (i32.add (i32.mul (local.get $k) (i32.const 4)) (local.get $j)) (i32.const 2))))))

  ;; C = A * B (mat_mult of the C solution, m=4 n=3 p=4)
  (func $mat_mult (local $i i32) (local $j i32) (local $k i32) (local $s f64)
    (local.set $i (i32.const 0))
    (loop $li
      (local.set $j (i32.const 0))
      (loop $lj
        (local.set $s (f64.const 0))
        (local.set $k (i32.const 0))
        (loop $lk
          (local.set $s (f64.add (local.get $s) (f64.mul (call $a (local.get $i) (local.get $k)) (call $b (local.get $k) (local.get $j)))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $lk (i32.lt_s (local.get $k) (i32.const 3))))
        (f64.store (i32.add (i32.const 2048) (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 4)) (local.get $j)) (i32.const 3))) (local.get $s))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $lj (i32.lt_s (local.get $j) (i32.const 4))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $li (i32.lt_s (local.get $i) (i32.const 4)))))

  (func $mat_show (local $i i32) (local $j i32)
    (local.set $i (i32.const 0))
    (loop $li
      (call $putc (i32.const 91)) ;; [
      (local.set $j (i32.const 0))
      (loop $lj
        (if (i32.gt_s (local.get $j) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_f8 (f64.load (i32.add (i32.const 2048) (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 4)) (local.get $j)) (i32.const 3)))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $lj (i32.lt_s (local.get $j) (i32.const 4))))
      (call $putc (i32.const 93)) ;; ]
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $li (i32.lt_s (local.get $i) (i32.const 4)))))

  (func (export "_start")
    (call $mat_mult)
    (call $mat_show)
    (call $flush))
)
