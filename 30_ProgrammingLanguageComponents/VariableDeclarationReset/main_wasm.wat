;; Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WebAssembly locals are function-wide, so the first loop resets $prev to 0 by hand at the top of
;; each iteration (what a block-scoped declaration does in C); the second loop never resets it.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; s = {1, 2, 2, 3, 4, 4, 5} as i32 at offset 64
  (data (i32.const 64) "\01\00\00\00\02\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00\04\00\00\00\05\00\00\00")

  ;; print one digit (i < 10) followed by a newline, via iovec at 0 and buffer at 16
  (func $print_digit (param $d i32)
    (i32.store8 (i32.const 16) (i32.add (local.get $d) (i32.const 48)))
    (i32.store8 (i32.const 17) (i32.const 10))
    (i32.store (i32.const 0) (i32.const 16))
    (i32.store (i32.const 4) (i32.const 2))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $main (export "_start")
    (local $i i32) (local $curr i32) (local $prev i32) (local $gprev i32)

    ;; first loop: prev is created anew (0) each time around: no output
    (local.set $i (i32.const 0))
    (block $done1
      (loop $l1
        (br_if $done1 (i32.ge_s (local.get $i) (i32.const 7)))
        (local.set $curr (i32.load (i32.add (i32.const 64) (i32.mul (local.get $i) (i32.const 4)))))
        (local.set $prev (i32.const 0))
        (if (i32.and (i32.gt_s (local.get $i) (i32.const 0)) (i32.eq (local.get $curr) (local.get $prev)))
          (then (call $print_digit (local.get $i))))
        (local.set $prev (local.get $curr))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))

    ;; second loop: gprev lives across iterations
    (local.set $i (i32.const 0))
    (block $done2
      (loop $l2
        (br_if $done2 (i32.ge_s (local.get $i) (i32.const 7)))
        (local.set $curr (i32.load (i32.add (i32.const 64) (i32.mul (local.get $i) (i32.const 4)))))
        (if (i32.and (i32.gt_s (local.get $i) (i32.const 0)) (i32.eq (local.get $curr) (local.get $gprev)))
          (then (call $print_digit (local.get $i))))
        (local.set $gprev (local.get $curr))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))))
