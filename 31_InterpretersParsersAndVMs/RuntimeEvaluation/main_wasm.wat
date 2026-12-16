;; Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   2048.. the expression text
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $src i32 (i32.const 2048))
  (global $len i32 (i32.const 10))
  (global $pos (mut i32) (i32.const 0))
  (global $va (mut i32) (i32.const 0))
  (global $vb (mut i32) (i32.const 0))

  (data (i32.const 2048) "abs(a * b)")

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

  ;; ---- the evaluator ----
  ;; byte at index i of the expression text, 0 past the end
  (func $byte (param $i i32) (result i32)
    (if (result i32) (i32.ge_u (local.get $i) (global.get $len))
      (then (i32.const 0))
      (else (i32.load8_u (i32.add (global.get $src) (local.get $i))))))

  ;; skip spaces, return the current byte
  (func $peek (result i32)
    (block $done
      (loop $skip
        (br_if $done (i32.ne (call $byte (global.get $pos)) (i32.const 32)))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (br $skip)))
    (call $byte (global.get $pos)))

  (func $is_digit (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))

  (func $is_alpha (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122))))

  ;; unary := '-' unary | integer | 'abs' '(' expr ')' | 'a' | 'b'
  (func $unary (result i32) (local $c i32) (local $n i32) (local $start i32) (local $nlen i32)
    (local.set $c (call $peek))
    (if (i32.eq (local.get $c) (i32.const 45)) ;; '-'
      (then
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (return (i32.sub (i32.const 0) (call $unary)))))
    (if (call $is_digit (local.get $c))
      (then
        (loop $digits
          (local.set $n
            (i32.add (i32.mul (local.get $n) (i32.const 10))
                     (i32.sub (call $byte (global.get $pos)) (i32.const 48))))
          (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
          (br_if $digits (call $is_digit (call $byte (global.get $pos)))))
        (return (local.get $n))))
    (if (call $is_alpha (local.get $c))
      (then
        (local.set $start (global.get $pos))
        (loop $name
          (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
          (br_if $name (call $is_alpha (call $byte (global.get $pos)))))
        (local.set $nlen (i32.sub (global.get $pos) (local.get $start)))
        ;; name == "abs"
        (if (i32.and
              (i32.and (i32.eq (local.get $nlen) (i32.const 3))
                       (i32.eq (call $byte (local.get $start)) (i32.const 97)))
              (i32.and (i32.eq (call $byte (i32.add (local.get $start) (i32.const 1))) (i32.const 98))
                       (i32.eq (call $byte (i32.add (local.get $start) (i32.const 2))) (i32.const 115))))
          (then
            (if (i32.ne (call $peek) (i32.const 40)) (then (unreachable)))
            (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
            (local.set $n (call $expr))
            (if (i32.ne (call $peek) (i32.const 41)) (then (unreachable)))
            (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
            (if (i32.lt_s (local.get $n) (i32.const 0))
              (then (local.set $n (i32.sub (i32.const 0) (local.get $n)))))
            (return (local.get $n))))
        (if (i32.eq (local.get $nlen) (i32.const 1))
          (then
            (if (i32.eq (call $byte (local.get $start)) (i32.const 97)) ;; 'a'
              (then (return (global.get $va))))
            (if (i32.eq (call $byte (local.get $start)) (i32.const 98)) ;; 'b'
              (then (return (global.get $vb))))))))
    (unreachable))

  ;; expr := unary { '*' unary }
  (func $expr (result i32) (local $v i32)
    (local.set $v (call $unary))
    (block $done
      (loop $more
        (br_if $done (i32.ne (call $peek) (i32.const 42))) ;; '*'
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (local.set $v (i32.mul (local.get $v) (call $unary)))
        (br $more)))
    (local.get $v))

  (func $_start (export "_start") (local $v i32)
    (global.set $va (i32.const -5))
    (global.set $vb (i32.const 7))
    (local.set $v (call $expr))
    (if (i32.ne (call $peek) (i32.const 0)) (then (unreachable)))
    (call $put_int (local.get $v))
    (call $putc (i32.const 10))
    (call $flush))
)
