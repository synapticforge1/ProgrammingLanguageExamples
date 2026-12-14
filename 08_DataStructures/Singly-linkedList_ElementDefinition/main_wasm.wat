;; Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. list elements (bump allocated)
  ;;   4096..   output buffer (flushed once at the end)
  ;; An element is 8 bytes: i32 data at +0, i32 link to the next element at +4 (0 = none).
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 1024))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  ;; ---- the element: struct link { struct link *next; int data; } ----
  (func $new_link (param $data i32) (param $next i32) (result i32) (local $e i32)
    (local.set $e (global.get $heap))
    (global.set $heap (i32.add (local.get $e) (i32.const 8)))
    (i32.store (local.get $e) (local.get $data))
    (i32.store offset=4 (local.get $e) (local.get $next))
    (local.get $e))

  (func $show (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $p)))
        (call $put_int (i32.load (local.get $p)))
        (if (i32.load offset=4 (local.get $p))
          (then
            (call $putc (i32.const 32)) (call $putc (i32.const 45))
            (call $putc (i32.const 62)) (call $putc (i32.const 32)))) ;; " -> "
        (local.set $p (i32.load offset=4 (local.get $p)))
        (br $next)))
    (call $putc (i32.const 10))) ;; '\n'

  (func (export "_start") (local $head i32) (local $tail i32) (local $n i32) (local $e i32)
    ;; append 1, 2, 3 at the tail
    (local.set $n (i32.const 1))
    (loop $build
      (local.set $e (call $new_link (local.get $n) (i32.const 0)))
      (if (local.get $tail)
        (then (i32.store offset=4 (local.get $tail) (local.get $e)))
        (else (local.set $head (local.get $e))))
      (local.set $tail (local.get $e))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $build (i32.le_s (local.get $n) (i32.const 3))))
    (call $show (local.get $head))
    ;; the data member is mutable
    (i32.store (i32.load offset=4 (local.get $head)) (i32.const 20))
    (call $show (local.get $head))
    ;; so is the link: unlink the middle element
    (i32.store offset=4 (local.get $head)
      (i32.load offset=4 (i32.load offset=4 (local.get $head))))
    (call $show (local.get $head))
    (call $flush)))
