;; Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128..  text constants
  ;;   1024..   the stack (i32 cells)   4096.. output buffer (flushed once)
  (global $out (mut i32) (i32.const 4096))
  (global $stk i32 (i32.const 1024))
  (global $sp (mut i32) (i32.const 0))   ;; number of elements on the stack

  (data (i32.const 128) "empty: ")      ;; 7 bytes
  (data (i32.const 136) "true")         ;; 4 bytes
  (data (i32.const 144) "false")        ;; 5 bytes
  (data (i32.const 152) "push ")        ;; 5 bytes
  (data (i32.const 160) "pop ")         ;; 4 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the stack ----
  (func $empty (result i32)
    (i32.eqz (global.get $sp)))

  (func $push (param $x i32)
    (i32.store
      (i32.add (global.get $stk) (i32.shl (global.get $sp) (i32.const 2)))
      (local.get $x))
    (global.set $sp (i32.add (global.get $sp) (i32.const 1))))

  (func $pop (result i32)
    (global.set $sp (i32.sub (global.get $sp) (i32.const 1)))
    (i32.load (i32.add (global.get $stk) (i32.shl (global.get $sp) (i32.const 2)))))

  ;; prints "empty: true" or "empty: false"
  (func $print_empty
    (call $put_str (i32.const 128) (i32.const 7))
    (if (call $empty)
      (then (call $put_str (i32.const 136) (i32.const 4)))
      (else (call $put_str (i32.const 144) (i32.const 5))))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $i i32)
    (call $print_empty)
    (local.set $i (i32.const 1))
    (loop $pushing
      (call $push (local.get $i))
      (call $put_str (i32.const 152) (i32.const 5))
      (call $put_int (local.get $i))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pushing (i32.le_s (local.get $i) (i32.const 3))))
    (call $print_empty)
    (block $done
      (loop $popping
        (br_if $done (call $empty))
        (call $put_str (i32.const 160) (i32.const 4))
        (call $put_int (call $pop))
        (call $putc (i32.const 10))
        (br $popping)))
    (call $print_empty)
    (call $flush)))
