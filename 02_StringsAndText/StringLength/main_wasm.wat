;; Rosetta Code: String length - https://rosettacode.org/wiki/String_length
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the UTF-8 test strings (13, 7 and 28 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "Hello, World!")
  (data (i32.const 1040) "møøse")
  (data (i32.const 1056) "𝔘𝔫𝔦𝔠𝔬𝔡𝔢")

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

  ;; copy len bytes from ptr to the output buffer
  (func $put_bytes (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; code points: every byte except UTF-8 continuation bytes (10xxxxxx) starts one
  (func $char_length (param $ptr i32) (param $len i32) (result i32) (local $i i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (if (i32.ne
              (i32.and (i32.load8_u (i32.add (local.get $ptr) (local.get $i))) (i32.const 0xC0))
              (i32.const 0x80))
          (then (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; "<s>: <bytes> bytes, <chars> characters\n"
  (func $show (param $ptr i32) (param $len i32)
    (call $put_bytes (local.get $ptr) (local.get $len))
    (call $putc (i32.const 58)) (call $putc (i32.const 32))
    (call $put_int (local.get $len))
    (call $put_bytes (i32.const 2048) (i32.const 8))
    (call $put_int (call $char_length (local.get $ptr) (local.get $len)))
    (call $put_bytes (i32.const 2064) (i32.const 11))
    (call $putc (i32.const 10)))

  (data (i32.const 2048) " bytes, ")
  (data (i32.const 2064) " characters")

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start")
    (call $show (i32.const 1024) (i32.const 13))
    (call $show (i32.const 1040) (i32.const 7))
    (call $show (i32.const 1056) (i32.const 28))
    (call $flush))
)
