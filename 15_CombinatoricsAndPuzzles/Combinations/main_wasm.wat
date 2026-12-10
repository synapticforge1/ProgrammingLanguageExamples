;; Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; print the set bits of $chosen (below $pool) as digits separated by spaces (all values are < 10)
  (func $print_set (param $pool i32) (param $chosen i32) (local $i i32) (local $first i32)
    (local.set $first (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $pool)))
        (if (i32.and (local.get $chosen) (i32.shl (i32.const 1) (local.get $i)))
          (then
            (if (i32.eqz (local.get $first)) (then (call $putc (i32.const 32))))
            (call $putc (i32.add (i32.const 48) (local.get $i)))
            (local.set $first (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  ;; the C solution: choose item $at (set its bit) or skip it
  (func $comb (param $pool i32) (param $need i32) (param $chosen i32) (param $at i32)
    (if (i32.lt_s (local.get $pool) (i32.add (local.get $need) (local.get $at)))
      (then (return))) ;; not enough bits left
    (if (i32.eqz (local.get $need))
      (then
        (call $print_set (local.get $pool) (local.get $chosen))
        (return)))
    (call $comb (local.get $pool) (i32.sub (local.get $need) (i32.const 1))
      (i32.or (local.get $chosen) (i32.shl (i32.const 1) (local.get $at)))
      (i32.add (local.get $at) (i32.const 1)))
    (call $comb (local.get $pool) (local.get $need) (local.get $chosen)
      (i32.add (local.get $at) (i32.const 1))))

  (func (export "_start")
    (call $comb (i32.const 5) (i32.const 3) (i32.const 0) (i32.const 0))
    (call $flush)))
