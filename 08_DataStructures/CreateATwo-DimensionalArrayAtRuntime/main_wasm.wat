;; Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the rows x cols i32 array (row-major)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $rows i32 (i32.const 4))
  (global $cols i32 (i32.const 5))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  ;; ---- array access: element address = arr + (row * cols + col) * 4 ----
  (func $addr (param $i i32) (param $j i32) (result i32)
    (i32.add (global.get $arr)
      (i32.shl
        (i32.add (i32.mul (local.get $i) (global.get $cols)) (local.get $j))
        (i32.const 2))))

  (func (export "_start") (local $i i32) (local $j i32)
    ;; fill: array[i][j] = 1 + i + j
    (block $filled
      (loop $fill_row
        (br_if $filled (i32.ge_u (local.get $i) (global.get $rows)))
        (local.set $j (i32.const 0))
        (block $row_done
          (loop $fill_col
            (br_if $row_done (i32.ge_u (local.get $j) (global.get $cols)))
            (i32.store (call $addr (local.get $i) (local.get $j))
              (i32.add (i32.add (i32.const 1) (local.get $i)) (local.get $j)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $fill_col)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $fill_row)))
    ;; print rows as "[ a, b, c ]"
    (local.set $i (i32.const 0))
    (block $printed
      (loop $print_row
        (br_if $printed (i32.ge_u (local.get $i) (global.get $rows)))
        (call $putc (i32.const 91)) ;; '['
        (call $putc (i32.const 32)) ;; ' '
        (local.set $j (i32.const 0))
        (block $cols_done
          (loop $print_col
            (br_if $cols_done (i32.ge_u (local.get $j) (global.get $cols)))
            (if (i32.gt_u (local.get $j) (i32.const 0))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
            (call $put_int (i32.load (call $addr (local.get $i) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $print_col)))
        (call $putc (i32.const 32)) ;; ' '
        (call $putc (i32.const 93)) ;; ']'
        (call $putc (i32.const 10)) ;; '\n'
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $print_row)))
    (call $flush)))
