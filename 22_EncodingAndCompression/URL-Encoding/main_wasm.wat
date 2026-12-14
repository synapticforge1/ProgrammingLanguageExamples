;; Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the input strings (15 and 29 bytes, the second at 1040)    2048..  the hex digits
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "http://foo bar/")
  (data (i32.const 1040) "Hello, World! ~-._*'()+ \c3\a9\e2\82\ac") ;; the last 5 bytes are é€ in UTF-8
  (data (i32.const 2048) "0123456789ABCDEF")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; 1 when c is 0-9, A-Z or a-z (everything else is escaped)
  (func $unreserved (param $c i32) (result i32)
    (i32.or
      (i32.or
        (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
        (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90))))
      (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122)))))

  (func $encode (param $ptr i32) (param $len i32) (local $i i32) (local $c i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (if (call $unreserved (local.get $c))
          (then (call $putc (local.get $c)))
          (else
            (call $putc (i32.const 37)) ;; '%'
            (call $putc (i32.load8_u (i32.add (i32.const 2048) (i32.shr_u (local.get $c) (i32.const 4)))))
            (call $putc (i32.load8_u (i32.add (i32.const 2048) (i32.and (local.get $c) (i32.const 15)))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start")
    (call $encode (i32.const 1024) (i32.const 15))
    (call $putc (i32.const 10)) ;; '\n'
    (call $encode (i32.const 1040) (i32.const 29))
    (call $putc (i32.const 10)) ;; '\n'
    (call $flush)))
