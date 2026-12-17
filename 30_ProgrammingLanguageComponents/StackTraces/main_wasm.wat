;; Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). WebAssembly cannot read its own call stack, so by D73
;; each function pushes its frame id on a stack kept in memory, and $inner prints it, innermost first, through fd_write. Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; frame texts at 0: inner 0 (25 bytes), middle 25 (26), outer 51 (25), main 76 (24)
  (data (i32.const 0)  "at inner (main_wasm.wat)\n")
  (data (i32.const 25) "at middle (main_wasm.wat)\n")
  (data (i32.const 51) "at outer (main_wasm.wat)\n")
  (data (i32.const 76) "at main (main_wasm.wat)\n")
  ;; table at 128: for frame id n, (offset, length) as two i32 at 128 + 8n
  (data (i32.const 128) "\00\00\00\00\19\00\00\00\19\00\00\00\1a\00\00\00\33\00\00\00\19\00\00\00\4c\00\00\00\18\00\00\00")
  ;; the stack of frame ids lives at 1024, 4 bytes each
  (global $depth (mut i32) (i32.const 0))

  (func $push (param $id i32)
    (i32.store (i32.add (i32.const 1024) (i32.shl (global.get $depth) (i32.const 2))) (local.get $id))
    (global.set $depth (i32.add (global.get $depth) (i32.const 1))))
  (func $pop (global.set $depth (i32.sub (global.get $depth) (i32.const 1))))

  (func $inner
    (local $i i32) (local $id i32)
    (call $push (i32.const 0))
    (local.set $i (i32.sub (global.get $depth) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.lt_s (local.get $i) (i32.const 0)))
        (local.set $id (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))
        (i32.store (i32.const 200) (i32.load (i32.add (i32.const 128) (i32.shl (local.get $id) (i32.const 3)))))
        (i32.store (i32.const 204) (i32.load (i32.add (i32.const 132) (i32.shl (local.get $id) (i32.const 3)))))
        (drop (call $fd_write (i32.const 1) (i32.const 200) (i32.const 1) (i32.const 208)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br $next)))
    (call $pop))
  (func $middle (call $push (i32.const 1)) (call $inner) (call $pop))
  (func $outer (call $push (i32.const 2)) (call $middle) (call $pop))
  (func (export "_start") (call $push (i32.const 3)) (call $outer) (call $pop))
)
