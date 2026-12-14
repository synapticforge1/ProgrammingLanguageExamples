;; Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the Base64 text (120 bytes)
  ;;   4096..   decoded output (written by $decode, flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $src i32 (i32.const 1024))
  (global $len i32 (i32.const 120))

  ;; Decodes to: "To err is human, but to really foul things up you need a computer.\n    -- Paul R. Ehrlich"
  (data (i32.const 1024) "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; Base64 alphabet index of a character, or -1.
  (func $find_index (param $v i32) (result i32)
    (if (i32.and (i32.ge_u (local.get $v) (i32.const 65)) (i32.le_u (local.get $v) (i32.const 90)))
      (then (return (i32.sub (local.get $v) (i32.const 65)))))
    (if (i32.and (i32.ge_u (local.get $v) (i32.const 97)) (i32.le_u (local.get $v) (i32.const 122)))
      (then (return (i32.add (i32.sub (local.get $v) (i32.const 97)) (i32.const 26)))))
    (if (i32.and (i32.ge_u (local.get $v) (i32.const 48)) (i32.le_u (local.get $v) (i32.const 57)))
      (then (return (i32.add (i32.sub (local.get $v) (i32.const 48)) (i32.const 52)))))
    (if (i32.eq (local.get $v) (i32.const 43)) (then (return (i32.const 62))))
    (if (i32.eq (local.get $v) (i32.const 47)) (then (return (i32.const 63))))
    (i32.const -1))

  (func $src_at (param $i i32) (result i32)
    (i32.load8_u (i32.add (global.get $src) (local.get $i))))

  (func $decode (local $i i32) (local $b3 i32) (local $b4 i32) (local $i1 i32) (local $i2 i32) (local $i3 i32) (local $i4 i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (i32.add (local.get $i) (i32.const 3)) (global.get $len)))
        (local.set $b3 (call $src_at (i32.add (local.get $i) (i32.const 2))))   ;; might be the first padding byte
        (local.set $b4 (call $src_at (i32.add (local.get $i) (i32.const 3))))   ;; might be the first or second padding byte
        (local.set $i1 (call $find_index (call $src_at (local.get $i))))
        (local.set $i2 (call $find_index (call $src_at (i32.add (local.get $i) (i32.const 1)))))
        ;; first byte: six bits of i1, two bits of i2
        (call $putc (i32.or (i32.shl (local.get $i1) (i32.const 2)) (i32.shr_u (local.get $i2) (i32.const 4))))
        (if (i32.ne (local.get $b3) (i32.const 61))
          (then
            (local.set $i3 (call $find_index (local.get $b3)))
            ;; second byte: four bits of i2, four bits of i3
            (call $putc (i32.and (i32.const 255)
              (i32.or (i32.shl (i32.and (local.get $i2) (i32.const 15)) (i32.const 4))
                      (i32.shr_u (local.get $i3) (i32.const 2)))))
            (if (i32.ne (local.get $b4) (i32.const 61))
              (then
                (local.set $i4 (call $find_index (local.get $b4)))
                ;; third byte: two bits of i3, six bits of i4
                (call $putc (i32.and (i32.const 255)
                  (i32.or (i32.shl (i32.and (local.get $i3) (i32.const 3)) (i32.const 6))
                          (local.get $i4)))))))) 
        (local.set $i (i32.add (local.get $i) (i32.const 4)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func (export "_start")
    (call $decode)
    (call $putc (i32.const 10))
    (call $flush))
)
