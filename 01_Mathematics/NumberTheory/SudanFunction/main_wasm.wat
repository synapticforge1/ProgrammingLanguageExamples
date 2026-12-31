;; Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 scratch, 128.. the text "F(1,3,3) =  " (12 bytes)
  (data (i32.const 128) "F(1,3,3) =  ")

  (func $F (param $n i32) (param $x i32) (param $y i32) (result i32)
    (if (i32.eqz (local.get $n))
      (then (return (i32.add (local.get $x) (local.get $y)))))
    (if (i32.eqz (local.get $y))
      (then (return (local.get $x))))
    (call $F
      (i32.sub (local.get $n) (i32.const 1))
      (call $F (local.get $n) (local.get $x) (i32.sub (local.get $y) (i32.const 1)))
      (i32.add
        (call $F (local.get $n) (local.get $x) (i32.sub (local.get $y) (i32.const 1)))
        (local.get $y))))

  ;; writes the decimal digits of $v (>= 0) at 192.., then a newline; returns the end address
  (func $put_int (param $v i32) (result i32) (local $p i32) (local $q i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (local.set $q (i32.const 140))
    (loop $emit
      (i32.store8 (local.get $q) (i32.load8_u (local.get $p)))
      (local.set $q (i32.add (local.get $q) (i32.const 1)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64))))
    (i32.store8 (local.get $q) (i32.const 10))
    (i32.add (local.get $q) (i32.const 1)))

  (func (export "_start") (local $end i32)
    (local.set $end (call $put_int (call $F (i32.const 1) (i32.const 3) (i32.const 3))))
    (i32.store (i32.const 0) (i32.const 128))
    (i32.store (i32.const 4) (i32.sub (local.get $end) (i32.const 128)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))
