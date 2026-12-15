;; Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   s = "abcdefgh" (8 bytes), 1040.. "cd" (2 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "abcdefgh")
  (data (i32.const 1040) "cd")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print len bytes of s starting at offset off, then a newline
  (func $show (param $off i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (i32.const 1024) (i32.add (local.get $off) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  ;; index of the first occurrence of the sub bytes at 1040 (len bytes) in s (8 bytes), or -1
  (func $index_of (param $len i32) (result i32) (local $i i32) (local $j i32) (local $ok i32)
    (loop $outer
      (local.set $j (i32.const 0))
      (local.set $ok (i32.const 1))
      (block $mismatch
        (loop $inner
          (br_if $mismatch (i32.ge_u (local.get $j) (local.get $len)))
          (if (i32.ne
                (i32.load8_u (i32.add (i32.const 1024) (i32.add (local.get $i) (local.get $j))))
                (i32.load8_u (i32.add (i32.const 1040) (local.get $j))))
            (then (local.set $ok (i32.const 0)) (br $mismatch)))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br $inner)))
      (if (local.get $ok) (then (return (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $outer (i32.le_u (local.get $i) (i32.sub (i32.const 8) (local.get $len)))))
    (i32.const -1))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start") (local $n i32) (local $m i32) (local $indx i32)
    (local.set $n (i32.const 2))
    (local.set $m (i32.const 3))
    ;; starting from n=2 characters in and m=3 in length;
    (call $show (i32.sub (local.get $n) (i32.const 1)) (local.get $m))
    ;; starting from n characters in, up to the end of the string;
    (call $show (i32.sub (local.get $n) (i32.const 1)) (i32.sub (i32.const 8) (i32.sub (local.get $n) (i32.const 1))))
    ;; whole string minus last character;
    (call $show (i32.const 0) (i32.const 7))
    ;; starting from a known character 'd' within the string and of m length;
    ;; a known character is a 1-byte substring: put 'd' at 1040 and search for 1 byte
    (i32.store8 (i32.const 1040) (i32.const 100))
    (local.set $indx (call $index_of (i32.const 1)))
    (call $show (local.get $indx) (local.get $m))
    ;; starting from a known substring "cd" within the string and of m length.
    (i32.store8 (i32.const 1040) (i32.const 99))
    (i32.store8 (i32.const 1041) (i32.const 100))
    (local.set $indx (call $index_of (i32.const 2)))
    (call $show (local.get $indx) (local.get $m))
    (call $flush))
)
