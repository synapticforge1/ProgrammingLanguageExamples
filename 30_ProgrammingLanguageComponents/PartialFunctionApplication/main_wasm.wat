;; Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Partial application: fs takes a table index of the function and a sequence; $partial binds the function
;; (here by storing the table index in a closure record), leaving a callable that needs only the sequence.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 written, 16..31 input sequence (4 x i32: 1 2 3 4), 32..47 result sequence,
  ;; 64..71 closure record of the partial (bound function table index at 64, fs table index at 68),
  ;; 4096.. output buffer
  (data (i32.const 16) "\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00")

  (type $int_fn (func (param i32) (result i32)))
  (type $fs_fn (func (param i32 i32 i32)))      ;; (f_index, src, dst)
  (type $part_fn (func (param i32 i32 i32)))    ;; (closure, src, dst)

  (table 5 funcref)
  (elem (i32.const 0) $f1 $f2 $fs $call_partial)

  (global $out (mut i32) (i32.const 4096))

  (func $f1 (type $int_fn) (i32.mul (local.get 0) (i32.const 2)))
  (func $f2 (type $int_fn) (i32.mul (local.get 0) (local.get 0)))

  ;; fs(f, src, dst): apply table function f to the four elements of src
  (func $fs (type $fs_fn)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 4)))
        (i32.store
          (i32.add (local.get 2) (i32.shl (local.get $i) (i32.const 2)))
          (call_indirect (type $int_fn)
            (i32.load (i32.add (local.get 1) (i32.shl (local.get $i) (i32.const 2))))
            (local.get 0)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; partial(f, fs): returns the closure record address; the record holds the bound f and the fs index
  (func $partial (param $f i32) (param $fsidx i32) (result i32)
    (i32.store (i32.const 64) (local.get $f))
    (i32.store (i32.const 68) (local.get $fsidx))
    (i32.const 64))

  ;; call_partial(closure, src, dst): fs(closure.f, src, dst) with only the sequence supplied by the caller
  (func $call_partial (type $part_fn)
    (call_indirect (type $fs_fn)
      (i32.load (local.get 0)) (local.get 1) (local.get 2)
      (i32.load (i32.add (local.get 0) (i32.const 4)))))

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print a small non-negative integer
  (func $put_int (param $n i32)
    (if (i32.ge_u (local.get $n) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $n) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))

  ;; print the sequence at dst as "[a, b, c, d]\n"
  (func $show (param $dst i32)
    (local $i i32)
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 4)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_int (i32.load (i32.add (local.get $dst) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (local $c i32)
    ;; fsf1 = partial(f1, fs): table index 0 is f1, 2 is fs, 3 is call_partial
    (local.set $c (call $partial (i32.const 0) (i32.const 2)))
    (call_indirect (type $part_fn) (local.get $c) (i32.const 16) (i32.const 32) (i32.const 3))
    (call $show (i32.const 32))
    ;; fsf2 = partial(f2, fs)
    (local.set $c (call $partial (i32.const 1) (i32.const 2)))
    (call_indirect (type $part_fn) (local.get $c) (i32.const 16) (i32.const 32) (i32.const 3))
    (call $show (i32.const 32))
    ;; flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
