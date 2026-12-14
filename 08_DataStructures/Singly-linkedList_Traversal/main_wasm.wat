;; Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   256..    word data (below)       1024.. list elements (bump allocated)
  ;;   4096..   output buffer (flushed once at the end)
  ;; An element is 12 bytes: i32 text pointer at +0, i32 text length at +4, i32 link to the next element at +8 (0 = none).
  (data (i32.const 256) "bigfjordsvexquickwaltznymph")
  ;; offsets: big 256 (3), fjords 259 (6), vex 265 (3), quick 268 (5), waltz 273 (5), nymph 278 (5)
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 1024))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (loop $more
      (if (i32.gt_u (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.load8_u (local.get $p)))
          (local.set $p (i32.add (local.get $p) (i32.const 1)))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $more)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; allocate an element holding the text (ptr, len), linked to $next
  (func $new_link (param $ptr i32) (param $len i32) (param $next i32) (result i32) (local $e i32)
    (local.set $e (global.get $heap))
    (global.set $heap (i32.add (local.get $e) (i32.const 12)))
    (i32.store (local.get $e) (local.get $ptr))
    (i32.store offset=4 (local.get $e) (local.get $len))
    (i32.store offset=8 (local.get $e) (local.get $next))
    (local.get $e))

  (func (export "_start") (local $first i32) (local $iter i32)
    ;; build from the tail so each element links to the one after it
    (local.set $first (call $new_link (i32.const 278) (i32.const 5) (i32.const 0)))
    (local.set $first (call $new_link (i32.const 273) (i32.const 5) (local.get $first)))
    (local.set $first (call $new_link (i32.const 268) (i32.const 5) (local.get $first)))
    (local.set $first (call $new_link (i32.const 265) (i32.const 3) (local.get $first)))
    (local.set $first (call $new_link (i32.const 259) (i32.const 6) (local.get $first)))
    (local.set $first (call $new_link (i32.const 256) (i32.const 3) (local.get $first)))
    ;; for (iter = first; iter != NULL; iter = iter->next)
    (local.set $iter (local.get $first))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $iter)))
        (call $put_str (i32.load (local.get $iter)) (i32.load offset=4 (local.get $iter)))
        (if (i32.load offset=8 (local.get $iter))
          (then
            (call $putc (i32.const 32)) (call $putc (i32.const 45))
            (call $putc (i32.const 62)) (call $putc (i32.const 32))))
        (local.set $iter (i32.load offset=8 (local.get $iter)))
        (br $next)))
    (call $putc (i32.const 10))
    (call $flush)))
