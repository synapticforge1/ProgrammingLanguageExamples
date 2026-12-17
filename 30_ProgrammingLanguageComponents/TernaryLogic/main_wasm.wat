;; Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   2048..   NUL-terminated strings, 64 bytes apart
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 2048) "FALSE\00")
  (data (i32.const 2112) "TRUE \00")
  (data (i32.const 2176) "TRUE\00")
  (data (i32.const 2240) "MAYBE\00")
  (data (i32.const 2304) "\0aTrit logical inverse, '~'\0a\00")
  (data (i32.const 2368) "\0aTrit logical \00")
  (data (i32.const 2432) ", '\00")
  (data (i32.const 2496) "'\0a\00")
  (data (i32.const 2560) "and\00")
  (data (i32.const 2624) "or\00")
  (data (i32.const 2688) "exclusive-or\00")
  (data (i32.const 2752) "  ~\00")
  (data (i32.const 2816) "  \00")
  (data (i32.const 2880) " = \00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- trit text: the operand form pads TRUE to five columns, as the other languages print it ----
  (func $put_pad (param $v i32)
    (if (i32.eq (local.get $v) (i32.const 1))
      (then (call $put_str (i32.const 2112)))
      (else
        (if (i32.eq (local.get $v) (i32.const -1))
          (then (call $put_str (i32.const 2048)))
          (else (call $put_str (i32.const 2240)))))))

  (func $put_res (param $v i32)
    (if (i32.eq (local.get $v) (i32.const 1))
      (then (call $put_str (i32.const 2176)))
      (else
        (if (i32.eq (local.get $v) (i32.const -1))
          (then (call $put_str (i32.const 2048)))
          (else (call $put_str (i32.const 2240)))))))

  ;; ---- the operators: and is the minimum, or the maximum, xor the negated product ----
  (func $t_not (param $a i32) (result i32)
    (i32.sub (i32.const 0) (local.get $a)))

  (func $t_and (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.lt_s (local.get $a) (local.get $b))))

  (func $t_or (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.gt_s (local.get $a) (local.get $b))))

  (func $t_xor (param $a i32) (param $b i32) (result i32)
    (i32.sub (i32.const 0) (i32.mul (local.get $a) (local.get $b))))

  (func $apply (param $op i32) (param $a i32) (param $b i32) (result i32)
    (if (result i32) (i32.eq (local.get $op) (i32.const 0))
      (then (call $t_and (local.get $a) (local.get $b)))
      (else
        (if (result i32) (i32.eq (local.get $op) (i32.const 1))
          (then (call $t_or (local.get $a) (local.get $b)))
          (else (call $t_xor (local.get $a) (local.get $b)))))))

  ;; the values in print order: FALSE, TRUE, MAYBE
  (func $value (param $i i32) (result i32)
    (if (result i32) (i32.eqz (local.get $i))
      (then (i32.const -1))
      (else (if (result i32) (i32.eq (local.get $i) (i32.const 1))
        (then (i32.const 1))
        (else (i32.const 0))))))

  (func $show_op (param $op i32) (local $i i32) (local $j i32) (local $sym i32) (local $a i32) (local $b i32)
    ;; names are at 2560, 2624, 2688; symbols & | ^
    (local.set $sym (select (i32.const 38)
                      (select (i32.const 124) (i32.const 94) (i32.eq (local.get $op) (i32.const 1)))
                      (i32.eqz (local.get $op))))
    (call $put_str (i32.const 2368))
    (call $put_str (i32.add (i32.const 2560) (i32.mul (local.get $op) (i32.const 64))))
    (call $put_str (i32.const 2432))
    (call $putc (local.get $sym))
    (call $put_str (i32.const 2496))
    (local.set $i (i32.const 0))
    (block $done_i
      (loop $next_i
        (br_if $done_i (i32.ge_s (local.get $i) (i32.const 3)))
        (local.set $j (i32.const 0))
        (block $done_j
          (loop $next_j
            (br_if $done_j (i32.ge_s (local.get $j) (i32.const 3)))
            (local.set $a (call $value (local.get $i)))
            (local.set $b (call $value (local.get $j)))
            (call $put_str (i32.const 2816))
            (call $put_pad (local.get $a))
            (call $putc (i32.const 32))
            (call $putc (local.get $sym))
            (call $putc (i32.const 32))
            (call $put_pad (local.get $b))
            (call $put_str (i32.const 2880))
            (call $put_res (call $apply (local.get $op) (local.get $a) (local.get $b)))
            (call $putc (i32.const 10))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $next_j)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next_i))))

  (func (export "_start") (local $i i32) (local $a i32)
    (call $put_str (i32.const 2304))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (i32.const 3)))
        (local.set $a (call $value (local.get $i)))
        (call $put_str (i32.const 2752))
        (call $put_pad (local.get $a))
        (call $put_str (i32.const 2880))
        (call $put_res (call $t_not (local.get $a)))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $show_op (i32.const 0))
    (call $show_op (i32.const 1))
    (call $show_op (i32.const 2))
    (call $flush)))
