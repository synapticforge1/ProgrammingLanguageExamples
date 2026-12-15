;; Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the test string, 11 bytes: \b a \0 b \n \r c \f d 0xC3 0x83 (U+00C3 as UTF-8)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "\08\61\00\62\0a\0d\63\0c\64\c3\83")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; $ext = 0: keep bytes with 31 < b and b != 127 (control codes stripped); $ext = 1: keep 31 < b < 127
  (func $strip (param $ptr i32) (param $len i32) (param $ext i32) (local $i i32) (local $c i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (if (i32.and (i32.gt_u (local.get $c) (i32.const 31))
              (select (i32.lt_u (local.get $c) (i32.const 127)) (i32.ne (local.get $c) (i32.const 127)) (local.get $ext)))
          (then (call $putc (local.get $c))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start")
    (call $strip (i32.const 1024) (i32.const 11) (i32.const 0))
    (call $putc (i32.const 10))
    (call $strip (i32.const 1024) (i32.const 11) (i32.const 1))
    (call $putc (i32.const 10))
    (call $flush))
)
