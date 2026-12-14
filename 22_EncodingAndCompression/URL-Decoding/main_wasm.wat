;; Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the three encoded inputs, back to back (25, 41 and 9 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; decode to "http://foo bar/", "google.com/search?q=`Abdu'l-Bahá" (UTF-8) and "%25" (one pass)
  (data (i32.const 1024) "http%3A%2F%2Ffoo%20bar%2F" "google.com/search?q=%60Abdu%27l-Bah%C3%A1" "%25%32%35")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; hex digit value of ASCII $c, or -1
  (func $hexval (param $c i32) (result i32)
    (if (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
      (then (return (i32.sub (local.get $c) (i32.const 48)))))
    (if (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 102)))
      (then (return (i32.sub (local.get $c) (i32.const 87)))))
    (if (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 70)))
      (then (return (i32.sub (local.get $c) (i32.const 55)))))
    (i32.const -1))

  ;; decode the input into the output buffer; '+' becomes a space
  (func $decode (param $base i32) (param $len i32) (local $i i32) (local $c i32) (local $h i32) (local $l i32)
    (loop $next
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (local.set $c (i32.load8_u (i32.add (local.get $base) (local.get $i))))
          (if (i32.eq (local.get $c) (i32.const 43))
            (then (local.set $c (i32.const 32))))
          (if (i32.eq (local.get $c) (i32.const 37))
            (then
              (local.set $h (call $hexval (i32.load8_u (i32.add (local.get $base) (i32.add (local.get $i) (i32.const 1))))))
              (local.set $l (call $hexval (i32.load8_u (i32.add (local.get $base) (i32.add (local.get $i) (i32.const 2))))))
              (local.set $c (i32.add (i32.mul (local.get $h) (i32.const 16)) (local.get $l)))
              (local.set $i (i32.add (local.get $i) (i32.const 2)))))
          (call $putc (local.get $c))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $next)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func (export "_start")
    (call $decode (i32.const 1024) (i32.const 25))
    (call $putc (i32.const 10))
    (call $decode (i32.const 1049) (i32.const 41))
    (call $putc (i32.const 10))
    (call $decode (i32.const 1090) (i32.const 9))
    (call $putc (i32.const 10))
    (call $flush)))
