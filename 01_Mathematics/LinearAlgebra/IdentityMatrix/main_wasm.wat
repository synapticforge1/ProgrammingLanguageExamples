;; Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the header text         4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $n i32 (i32.const 5))

  ;; "\nIdentity_Matrix_n5: \n\n" is 23 bytes
  (data (i32.const 1024) "\nIdentity_Matrix_n5: \n\n")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; identity element (row, col): 1 on the diagonal, 0 elsewhere; printed as one digit
  (func $element (param $r i32) (param $c i32) (result i32)
    (i32.eq (local.get $r) (local.get $c)))

  (func (export "_start") (local $i i32) (local $j i32)
    ;; header
    (local.set $i (i32.const 0))
    (block $hdone
      (loop $hnext
        (br_if $hdone (i32.ge_u (local.get $i) (i32.const 23)))
        (call $putc (i32.load8_u (i32.add (i32.const 1024) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $hnext)))
    ;; rows
    (local.set $i (i32.const 0))
    (block $rdone
      (loop $rnext
        (br_if $rdone (i32.ge_u (local.get $i) (global.get $n)))
        (call $putc (i32.const 91)) ;; '['
        (local.set $j (i32.const 0))
        (block $cdone
          (loop $cnext
            (br_if $cdone (i32.ge_u (local.get $j) (global.get $n)))
            (if (i32.gt_u (local.get $j) (i32.const 0))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
            (call $putc (i32.add (i32.const 48) (call $element (local.get $i) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cnext)))
        (call $putc (i32.const 93)) ;; ']'
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $rnext)))
    (call $flush)))
