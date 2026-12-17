;; Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no nested functions: $make_item is a separate function that receives the address of the outer
;; function's counter (a cell in linear memory) and the separator, and modifies the counter through it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..63 scratch for int->text,
  ;; the counter cell at 100, text at 200.., output buffer at 4096..
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 200) ". ")      ;; separator, 2 bytes
  (data (i32.const 210) "first")   ;; 5 bytes
  (data (i32.const 220) "second")  ;; 6 bytes
  (data (i32.const 230) "third")   ;; 5 bytes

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

  ;; the inner function: writes one list item, reads the separator, modifies the outer counter through $counter
  (func $make_item (param $counter i32) (param $sep i32) (param $sepn i32) (param $item i32) (param $itemn i32)
    (call $put_int (i32.load (local.get $counter)))
    (call $put_str (local.get $sep) (local.get $sepn))
    (call $put_str (local.get $item) (local.get $itemn))
    (call $putc (i32.const 10))
    (i32.store (local.get $counter) (i32.add (i32.load (local.get $counter)) (i32.const 1))))

  ;; the outer function: owns the counter, given the separator
  (func $make_list (param $sep i32) (param $sepn i32)
    (i32.store (i32.const 100) (i32.const 1))
    (call $make_item (i32.const 100) (local.get $sep) (local.get $sepn) (i32.const 210) (i32.const 5))
    (call $make_item (i32.const 100) (local.get $sep) (local.get $sepn) (i32.const 220) (i32.const 6))
    (call $make_item (i32.const 100) (local.get $sep) (local.get $sepn) (i32.const 230) (i32.const 5)))

  (func (export "_start")
    (call $make_list (i32.const 200) (i32.const 2))
    (call $flush))
)
