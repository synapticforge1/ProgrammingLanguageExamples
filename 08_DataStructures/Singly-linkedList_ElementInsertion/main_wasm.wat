;; Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   list elements (bump allocated)
  ;;   4096..   output buffer (flushed once at the end)
  ;; An element is 8 bytes: i32 character at +0, i32 link to the next element at +4 (0 = none).
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 1024))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $new_link (param $data i32) (param $next i32) (result i32) (local $e i32)
    (local.set $e (global.get $heap))
    (global.set $heap (i32.add (local.get $e) (i32.const 8)))
    (i32.store (local.get $e) (local.get $data))
    (i32.store offset=4 (local.get $e) (local.get $next))
    (local.get $e))

  ;; insert_append(anchor, newlink): newlink takes over anchor's successor, anchor points at newlink
  (func $insert_append (param $anchor i32) (param $newlink i32)
    (i32.store offset=4 (local.get $newlink) (i32.load offset=4 (local.get $anchor)))
    (i32.store offset=4 (local.get $anchor) (local.get $newlink)))

  (func $show (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $p)))
        (call $putc (i32.load (local.get $p)))
        (if (i32.load offset=4 (local.get $p))
          (then
            (call $putc (i32.const 32)) (call $putc (i32.const 45))
            (call $putc (i32.const 62)) (call $putc (i32.const 32)))) ;; " -> "
        (local.set $p (i32.load offset=4 (local.get $p)))
        (br $next)))
    (call $putc (i32.const 10))) ;; '\n'

  (func (export "_start") (local $a i32) (local $b i32)
    (local.set $a (call $new_link (i32.const 65) (i32.const 0))) ;; 'A'
    (local.set $b (call $new_link (i32.const 66) (i32.const 0))) ;; 'B'
    (call $insert_append (local.get $a) (local.get $b))          ;; A -> B
    (call $show (local.get $a))
    (call $insert_append (local.get $a) (call $new_link (i32.const 67) (i32.const 0))) ;; 'C': A -> C -> B
    (call $show (local.get $a))
    (call $insert_append (local.get $b) (call $new_link (i32.const 68) (i32.const 0))) ;; 'D': A -> C -> B -> D
    (call $show (local.get $a))
    (call $flush)))
