;; Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; As in the C version, a function value is a heap cell {table index, pointer to itself}; Y builds such a cell
;; and the "almost" functions (fac, fib) recurse through the self pointer, never by name.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   2048.. function cell (8 bytes: fn index, self)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $cell i32 (i32.const 2048))

  (type $almost (func (param i32 i32) (result i32)))
  (table 2 funcref)
  (elem (i32.const 0) $fac $fib)

  (data (i32.const 128) "Factorial(1..10)   : ")   ;; 21 bytes
  (data (i32.const 160) "Fibonacci(1..10)   : ")   ;; 21 bytes

  ;; ---- output helpers ----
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

  ;; ---- the Y combinator ----
  ;; call(f, n): run the function stored in cell f
  (func $call (param $f i32) (param $n i32) (result i32)
    (call_indirect (type $almost) (local.get $f) (local.get $n) (i32.load (local.get $f))))

  ;; Y(fnIndex): a cell whose self pointer is itself
  (func $Y (param $fn i32) (result i32)
    (i32.store (global.get $cell) (local.get $fn))
    (i32.store offset=4 (global.get $cell) (global.get $cell))
    (global.get $cell))

  ;; almost-factorial: self is the cell, recursion goes through its self pointer
  (func $fac (param $self i32) (param $n i32) (result i32)
    (if (result i32) (i32.gt_s (local.get $n) (i32.const 1))
      (then (i32.mul (local.get $n)
              (call $call (i32.load offset=4 (local.get $self)) (i32.sub (local.get $n) (i32.const 1)))))
      (else (i32.const 1))))

  (func $fib (param $self i32) (param $n i32) (result i32)
    (if (result i32) (i32.gt_s (local.get $n) (i32.const 2))
      (then (i32.add
              (call $call (i32.load offset=4 (local.get $self)) (i32.sub (local.get $n) (i32.const 1)))
              (call $call (i32.load offset=4 (local.get $self)) (i32.sub (local.get $n) (i32.const 2)))))
      (else (i32.const 1))))

  (func $show (param $fnIndex i32) (param $label i32) (local $f i32) (local $i i32)
    (call $put_str (local.get $label) (i32.const 21))
    (local.set $f (call $Y (local.get $fnIndex)))
    (local.set $i (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.gt_s (local.get $i) (i32.const 10)))
        (if (i32.gt_s (local.get $i) (i32.const 1))
          (then (call $putc (i32.const 32)) (call $putc (i32.const 32))))
        (call $put_int (call $call (local.get $f) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show (i32.const 0) (i32.const 128))
    (call $show (i32.const 1) (i32.const 160))
    (call $flush)))
