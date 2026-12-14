;; Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   matrix a: 2x2 i32, stored row-major    1 2 3 4
  ;;   1040..   matrix b: 2x2 i32, stored column-major 1 3 2 4  (the same values as a, order='F')
  ;;   1100..   the 4 values of a reshaped vector
  ;;   2048..   the text labels   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $a i32 (i32.const 1024))
  (global $b i32 (i32.const 1040))
  (global $vec i32 (i32.const 1100))

  (data (i32.const 1024)
    "\01\00\00\00" "\02\00\00\00" "\03\00\00\00" "\04\00\00\00"
    "\01\00\00\00" "\03\00\00\00" "\02\00\00\00" "\04\00\00\00")
  (data (i32.const 2048) "a:\0a")                     ;; 2048, 3 bytes
  (data (i32.const 2051) "b:\0a")                     ;; 2051, 3 bytes
  (data (i32.const 2054) "reshaped a:\0a")            ;; 2054, 12 bytes
  (data (i32.const 2066) "reshaped b:\0a")            ;; 2066, 12 bytes
  (data (i32.const 2078) "reshaped b order a:\0a")    ;; 2078, 20 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (loop $next
      (if (i32.gt_s (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $next)))))

  (func $put_int (param $v i32) (local $p i32)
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

  ;; ---- the 2-D array: element (i, j) of a 2x2 block at $base; $fortran selects column-major storage ----
  (func $get (param $base i32) (param $fortran i32) (param $i i32) (param $j i32) (result i32)
    (i32.load
      (i32.add (local.get $base)
        (i32.shl
          (select
            (i32.add (i32.shl (local.get $j) (i32.const 1)) (local.get $i))
            (i32.add (i32.shl (local.get $i) (i32.const 1)) (local.get $j))
            (local.get $fortran))
          (i32.const 2)))))

  (func $print_matrix (param $base i32) (param $fortran i32) (local $i i32) (local $j i32)
    (loop $rows
      (call $putc (select (i32.const 91) (i32.const 32) (i32.eqz (local.get $i)))) ;; '[' or ' '
      (call $putc (i32.const 91))
      (local.set $j (i32.const 0))
      (loop $cols
        (if (local.get $j) (then (call $putc (i32.const 32))))
        (call $put_int (call $get (local.get $base) (local.get $fortran) (local.get $i) (local.get $j)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $cols (i32.lt_u (local.get $j) (i32.const 2))))
      (call $putc (i32.const 93))
      (if (local.get $i) (then (call $putc (i32.const 93))))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $rows (i32.lt_u (local.get $i) (i32.const 2))))
    (call $putc (i32.const 10)))

  ;; a.reshape(-1) when $order_f is 0 (row by row), a.reshape(-1, order='F') when 1 (column by column)
  (func $reshape (param $base i32) (param $fortran i32) (param $order_f i32) (local $o i32) (local $n i32)
    (loop $outer
      (local.set $n (i32.const 0))
      (loop $inner
        (i32.store
          (i32.add (global.get $vec)
            (i32.shl (i32.add (i32.shl (local.get $o) (i32.const 1)) (local.get $n)) (i32.const 2)))
          (if (result i32) (local.get $order_f)
            (then (call $get (local.get $base) (local.get $fortran) (local.get $n) (local.get $o)))
            (else (call $get (local.get $base) (local.get $fortran) (local.get $o) (local.get $n)))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br_if $inner (i32.lt_u (local.get $n) (i32.const 2))))
      (local.set $o (i32.add (local.get $o) (i32.const 1)))
      (br_if $outer (i32.lt_u (local.get $o) (i32.const 2)))))

  (func $print_vec (local $k i32)
    (call $putc (i32.const 91))
    (loop $next
      (if (local.get $k) (then (call $putc (i32.const 32))))
      (call $put_int (i32.load (i32.add (global.get $vec) (i32.shl (local.get $k) (i32.const 2)))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $k) (i32.const 4))))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10)))

  (func $main (export "_start")
    (call $put_str (i32.const 2048) (i32.const 3))
    (call $print_matrix (global.get $a) (i32.const 0))
    (call $put_str (i32.const 2051) (i32.const 3))
    (call $print_matrix (global.get $b) (i32.const 1))

    (call $put_str (i32.const 2054) (i32.const 12))
    (call $reshape (global.get $a) (i32.const 0) (i32.const 0))
    (call $print_vec)
    (call $putc (i32.const 10))

    (call $put_str (i32.const 2066) (i32.const 12))
    (call $reshape (global.get $b) (i32.const 1) (i32.const 0))
    (call $print_vec)
    (call $putc (i32.const 10))

    (call $put_str (i32.const 2078) (i32.const 20))
    (call $reshape (global.get $b) (i32.const 1) (i32.const 1))
    (call $print_vec)
    (call $flush))
)
