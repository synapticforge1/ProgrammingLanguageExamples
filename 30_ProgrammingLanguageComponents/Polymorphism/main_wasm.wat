;; Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WebAssembly has no classes: an object is a block of linear memory (type tag, x, y, r) and print is a call_indirect
;; through a function table indexed by the tag, which is the polymorphic call (0 = Point, 1 = Circle).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. text constants (below)
  ;;   4096..   output buffer (flushed once at the end)
  ;;   8192..   objects, 32 bytes each: tag i32 @0, x f64 @8, y f64 @16, r f64 @24
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "<Point x: ")      ;; 10 bytes
  (data (i32.const 1040) " y: ")            ;; 4 bytes
  (data (i32.const 1048) ">\0a")           ;; 2 bytes
  (data (i32.const 1056) "<Circle x: ")     ;; 11 bytes
  (data (i32.const 1072) " radius: ")       ;; 9 bytes

  (type $printty (func (param i32)))
  (table 2 funcref)
  (elem (i32.const 0) $print_point $print_circle)

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_u64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; v (>= 0) with 6 decimals: v scaled to millionths and rounded
  (func $put_f6 (param $v f64) (local $scaled i64) (local $div i64) (local $frac i64) (local $i i32)
    (local.set $scaled
      (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 1000000)))))
    (call $put_u64 (i64.div_u (local.get $scaled) (i64.const 1000000)))
    (call $putc (i32.const 46)) ;; '.'
    (local.set $frac (i64.rem_u (local.get $scaled) (i64.const 1000000)))
    (local.set $div (i64.const 100000))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 6)))
        (call $putc (i32.add (i32.const 48)
          (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $frac) (local.get $div)) (i64.const 10)))))
        (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the two classes ----
  ;; constructor: fill slot $slot with a tag, x, y and r; returns the object's address
  (func $mk (param $slot i32) (param $tag i32) (param $x f64) (param $y f64) (param $r f64) (result i32)
    (local $o i32)
    (local.set $o (i32.add (i32.const 8192) (i32.shl (local.get $slot) (i32.const 5))))
    (i32.store (local.get $o) (local.get $tag))
    (f64.store offset=8 (local.get $o) (local.get $x))
    (f64.store offset=16 (local.get $o) (local.get $y))
    (f64.store offset=24 (local.get $o) (local.get $r))
    (local.get $o))

  (func $print_point (param $o i32)
    (call $put_str (i32.const 1024) (i32.const 10))
    (call $put_f6 (f64.load offset=8 (local.get $o)))
    (call $put_str (i32.const 1040) (i32.const 4))
    (call $put_f6 (f64.load offset=16 (local.get $o)))
    (call $put_str (i32.const 1048) (i32.const 2)))

  (func $print_circle (param $o i32)
    (call $put_str (i32.const 1056) (i32.const 11))
    (call $put_f6 (f64.load offset=8 (local.get $o)))
    (call $put_str (i32.const 1040) (i32.const 4))
    (call $put_f6 (f64.load offset=16 (local.get $o)))
    (call $put_str (i32.const 1072) (i32.const 9))
    (call $put_f6 (f64.load offset=24 (local.get $o)))
    (call $put_str (i32.const 1048) (i32.const 2)))

  ;; the polymorphic print: the function is chosen by the object's tag
  (func $print (param $o i32)
    (call_indirect (type $printty) (local.get $o) (i32.load (local.get $o))))

  ;; print a new Point / Circle made in slot 0
  (func $show_point (param $x f64) (param $y f64)
    (call $print (call $mk (i32.const 0) (i32.const 0) (local.get $x) (local.get $y) (f64.const 0))))
  (func $show_circle (param $x f64) (param $y f64) (param $r f64)
    (call $print (call $mk (i32.const 0) (i32.const 1) (local.get $x) (local.get $y) (local.get $r))))

  (func $_start (local $p i32) (local $c i32)
    (call $show_point (f64.const 0) (f64.const 0))
    (call $show_point (f64.const 3) (f64.const 4))
    (call $show_point (f64.const 0) (f64.const 4))
    (call $show_point (f64.const 3) (f64.const 0))
    (call $show_circle (f64.const 0) (f64.const 0) (f64.const 1))
    (call $show_circle (f64.const 3) (f64.const 4) (f64.const 1))
    (call $show_circle (f64.const 3) (f64.const 4) (f64.const 7))
    (call $show_circle (f64.const 0) (f64.const 0) (f64.const 10))
    (call $show_circle (f64.const 127) (f64.const 0) (f64.const 1))

    (local.set $p (call $mk (i32.const 1) (i32.const 0) (f64.const 1.25) (f64.const 3.87) (f64.const 0)))
    (call $print (local.get $p))
    (f64.store offset=8 (local.get $p) (f64.const 10.81))
    (call $print (local.get $p))
    (local.set $c (call $mk (i32.const 2) (i32.const 1)
      (f64.load offset=8 (local.get $p)) (f64.load offset=16 (local.get $p)) (f64.const 21.4)))
    (call $print (local.get $c))
    (f64.store offset=8 (local.get $c) (f64.const 1))
    (call $print (local.get $c))
    (call $flush))
  (export "_start" (func $_start)))
