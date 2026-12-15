;; Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the words "knights" (7 bytes), "socks" (5), "brooms" (6)
  ;;   2048..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 2048))

  (data (i32.const 1024) "knights")
  (data (i32.const 1040) "socks")
  (data (i32.const 1056) "brooms")
  (data (i32.const 1072) "['")
  (data (i32.const 1080) "', '")
  (data (i32.const 1088) "']\0a")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; copy len bytes from ptr to the output buffer
  (func $put_bytes (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; "['<s minus first>', '<s minus last>', '<s minus both>']\n"
  (func $show (param $ptr i32) (param $len i32)
    (call $put_bytes (i32.const 1072) (i32.const 2))
    (call $put_bytes (i32.add (local.get $ptr) (i32.const 1)) (i32.sub (local.get $len) (i32.const 1)))
    (call $put_bytes (i32.const 1080) (i32.const 4))
    (call $put_bytes (local.get $ptr) (i32.sub (local.get $len) (i32.const 1)))
    (call $put_bytes (i32.const 1080) (i32.const 4))
    (call $put_bytes (i32.add (local.get $ptr) (i32.const 1)) (i32.sub (local.get $len) (i32.const 2)))
    (call $put_bytes (i32.const 1088) (i32.const 3)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 2048))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 2048)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 2048)))

  (func $main (export "_start")
    (call $show (i32.const 1024) (i32.const 7))
    (call $show (i32.const 1040) (i32.const 5))
    (call $show (i32.const 1056) (i32.const 6))
    (call $flush))
)
