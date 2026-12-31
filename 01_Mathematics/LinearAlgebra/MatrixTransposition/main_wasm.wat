;; Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   256.. the labels   1024.. the 3x3 matrix   1100.. its transpose
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $n i32 (i32.const 3))
  (global $m i32 (i32.const 1024))
  (global $t i32 (i32.const 1100))

  ;; "Original" at 256 (8 bytes), "Transposed" at 272 (10 bytes)
  (data (i32.const 256) "Original")
  (data (i32.const 272) "Transposed")

  ;; 1 2 3 / 4 5 6 / 7 8 9 as little-endian i32 values
  (data (i32.const 1024)
    "\01\00\00\00" "\02\00\00\00" "\03\00\00\00"
    "\04\00\00\00" "\05\00\00\00" "\06\00\00\00"
    "\07\00\00\00" "\08\00\00\00" "\09\00\00\00")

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

  ;; ---- matrix access: element (row, col) of the n x n matrix at base ----
  (func $get (param $base i32) (param $r i32) (param $c i32) (result i32)
    (i32.load (i32.add (local.get $base)
      (i32.shl (i32.add (i32.mul (local.get $r) (global.get $n)) (local.get $c)) (i32.const 2)))))

  (func $set (param $base i32) (param $r i32) (param $c i32) (param $v i32)
    (i32.store (i32.add (local.get $base)
      (i32.shl (i32.add (i32.mul (local.get $r) (global.get $n)) (local.get $c)) (i32.const 2)))
      (local.get $v)))

  ;; ---- the algorithm: t[col][row] = m[row][col] ----
  (func $transpose (local $row i32) (local $col i32)
    (block $rdone
      (loop $rnext
        (br_if $rdone (i32.ge_s (local.get $row) (global.get $n)))
        (local.set $col (i32.const 0))
        (block $cdone
          (loop $cnext
            (br_if $cdone (i32.ge_s (local.get $col) (global.get $n)))
            (call $set (global.get $t) (local.get $col) (local.get $row)
              (call $get (global.get $m) (local.get $row) (local.get $col)))
            (local.set $col (i32.add (local.get $col) (i32.const 1)))
            (br $cnext)))
        (local.set $row (i32.add (local.get $row) (i32.const 1)))
        (br $rnext))))

  (func $print_matrix (param $label i32) (param $len i32) (param $base i32) (local $row i32) (local $col i32)
    (call $put_str (local.get $label) (local.get $len))
    (call $putc (i32.const 58)) ;; ':'
    (call $putc (i32.const 10))
    (block $rdone
      (loop $rnext
        (br_if $rdone (i32.ge_s (local.get $row) (global.get $n)))
        (call $putc (i32.const 32))
        (call $putc (i32.const 32))
        (call $putc (i32.const 91)) ;; '['
        (local.set $col (i32.const 0))
        (block $cdone
          (loop $cnext
            (br_if $cdone (i32.ge_s (local.get $col) (global.get $n)))
            (if (i32.gt_s (local.get $col) (i32.const 0))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
            (call $put_int (call $get (local.get $base) (local.get $row) (local.get $col)))
            (local.set $col (i32.add (local.get $col) (i32.const 1)))
            (br $cnext)))
        (call $putc (i32.const 93)) ;; ']'
        (call $putc (i32.const 10))
        (local.set $row (i32.add (local.get $row) (i32.const 1)))
        (br $rnext)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $print_matrix (i32.const 256) (i32.const 8) (global.get $m))
    (call $transpose)
    (call $print_matrix (i32.const 272) (i32.const 10) (global.get $t))
    (call $flush)))
