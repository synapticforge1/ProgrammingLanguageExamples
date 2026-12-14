;; Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024.. a (5 x i32)   1056.. b (5 x i32)   1088.. c (10 x i32)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $a i32 (i32.const 1024))
  (global $b i32 (i32.const 1056))
  (global $c i32 (i32.const 1088))

  ;; a = 1, 2, 3, 4, 5 and b = 6, 6, 6, 6, 6 as little-endian i32 values
  (data (i32.const 1024)
    "\01\00\00\00" "\02\00\00\00" "\03\00\00\00" "\04\00\00\00" "\05\00\00\00")
  (data (i32.const 1056)
    "\06\00\00\00" "\06\00\00\00" "\06\00\00\00" "\06\00\00\00" "\06\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  ;; ---- concatenation: dst = x[0..xn] followed by y[0..yn] ----
  (func $concat (param $dst i32) (param $x i32) (param $xn i32) (param $y i32) (param $yn i32)
    (local $i i32)
    (block $d1
      (loop $l1
        (br_if $d1 (i32.ge_u (local.get $i) (local.get $xn)))
        (i32.store
          (i32.add (local.get $dst) (i32.shl (local.get $i) (i32.const 2)))
          (i32.load (i32.add (local.get $x) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    (local.set $i (i32.const 0))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.ge_u (local.get $i) (local.get $yn)))
        (i32.store
          (i32.add (local.get $dst) (i32.shl (i32.add (local.get $xn) (local.get $i)) (i32.const 2)))
          (i32.load (i32.add (local.get $y) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2))))

  ;; print "[v0, v1, ...]" for n values at ptr
  (func $show (param $ptr i32) (param $n i32) (local $i i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
        (call $put_int (i32.load (i32.add (local.get $ptr) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))) ;; ']'

  (func (export "_start")
    (call $concat (global.get $c) (global.get $a) (i32.const 5) (global.get $b) (i32.const 5))
    (call $show (global.get $a) (i32.const 5))
    (call $putc (i32.const 32)) (call $putc (i32.const 126)) (call $putc (i32.const 32)) ;; " ~ "
    (call $show (global.get $b) (i32.const 5))
    (call $putc (i32.const 32)) (call $putc (i32.const 61)) (call $putc (i32.const 62)) (call $putc (i32.const 32)) ;; " => "
    (call $show (global.get $c) (i32.const 10))
    (call $putc (i32.const 10))
    (call $flush)))
