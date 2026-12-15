;; Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
;; Transliterated from main_c3.c3 (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   "abcdé" as UTF-8 (6 bytes: 61 62 63 64 c3 a9)
  ;;   4096..   output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "abcdé")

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

  ;; decode the last UTF-8 code point of the len bytes at ptr
  (func $last_code_point (param $ptr i32) (param $len i32) (result i32)
    (local $i i32) (local $n i32) (local $cp i32)
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    ;; step back over continuation bytes (10xxxxxx)
    (block $found
      (loop $back
        (br_if $found
          (i32.ne (i32.and (i32.load8_u (i32.add (local.get $ptr) (local.get $i))) (i32.const 0xC0))
                  (i32.const 0x80)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br $back)))
    (local.set $n (i32.sub (local.get $len) (local.get $i)))
    (local.set $cp (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
    (if (i32.eq (local.get $n) (i32.const 2))
      (then (local.set $cp (i32.and (local.get $cp) (i32.const 0x1F)))))
    (if (i32.eq (local.get $n) (i32.const 3))
      (then (local.set $cp (i32.and (local.get $cp) (i32.const 0x0F)))))
    (if (i32.eq (local.get $n) (i32.const 4))
      (then (local.set $cp (i32.and (local.get $cp) (i32.const 0x07)))))
    (local.set $i (i32.add (local.get $i) (i32.const 1)))
    (block $done
      (loop $more
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $cp
          (i32.or (i32.shl (local.get $cp) (i32.const 6))
                  (i32.and (i32.load8_u (i32.add (local.get $ptr) (local.get $i))) (i32.const 0x3F))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $more)))
    (local.get $cp))

  (func (export "_start")
    (call $put_int (call $last_code_point (i32.const 1024) (i32.const 6)))
    (call $putc (i32.const 10))
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
