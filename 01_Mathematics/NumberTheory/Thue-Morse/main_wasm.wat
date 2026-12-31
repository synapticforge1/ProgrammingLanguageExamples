;; Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the sequence (ASCII '0'/'1'; xor 1 flips a digit)
  ;;   4096..   output buffer (flushed once at the end)
  (global $seq i32 (i32.const 1024))
  (global $out (mut i32) (i32.const 4096))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $print_seq (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (global.get $seq) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $len i32) (local $step i32) (local $i i32)
    (i32.store8 (global.get $seq) (i32.const 48)) ;; "0"
    (local.set $len (i32.const 1))
    (call $print_seq (local.get $len))
    (block $end
      (loop $steps
        (br_if $end (i32.ge_u (local.get $step) (i32.const 6)))
        ;; append the complement of the current sequence
        (local.set $i (i32.const 0))
        (block $copied
          (loop $copy
            (br_if $copied (i32.ge_u (local.get $i) (local.get $len)))
            (i32.store8
              (i32.add (global.get $seq) (i32.add (local.get $len) (local.get $i)))
              (i32.xor (i32.load8_u (i32.add (global.get $seq) (local.get $i))) (i32.const 1)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $copy)))
        (local.set $len (i32.shl (local.get $len) (i32.const 1)))
        (call $print_seq (local.get $len))
        (local.set $step (i32.add (local.get $step) (i32.const 1)))
        (br $steps)))
    (call $flush)))
