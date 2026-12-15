;; Rosetta Code: String append - https://rosettacode.org/wiki/String_append
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; The string buffer is linear memory: "12345678" is copied in, then "9!" is appended in place.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)

  (data (i32.const 0) "12345678")   ;; first string, 8 bytes
  (data (i32.const 8) "9!")         ;; string to append, 2 bytes

  ;; append(dst_len, src, n): copy n bytes from src to the end of the buffer at 100, return new length
  (func $append (param $len i32) (param $src i32) (param $n i32) (result i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (i32.store8
          (i32.add (i32.const 100) (i32.add (local.get $len) (local.get $i)))
          (i32.load8_u (i32.add (local.get $src) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.add (local.get $len) (local.get $n)))

  (func (export "_start")
    (local $len i32)
    (local.set $len (call $append (i32.const 0) (i32.const 0) (i32.const 8)))
    (local.set $len (call $append (local.get $len) (i32.const 8) (i32.const 2)))
    (i32.store8 (i32.add (i32.const 100) (local.get $len)) (i32.const 10))
    (local.set $len (i32.add (local.get $len) (i32.const 1)))
    ;; iovec at 200: pointer, length
    (i32.store (i32.const 200) (i32.const 100))
    (i32.store (i32.const 204) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 200) (i32.const 1) (i32.const 300))))
)
