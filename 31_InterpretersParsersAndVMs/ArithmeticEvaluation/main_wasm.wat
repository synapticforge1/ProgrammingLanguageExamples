;; Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Values are f64 and the result is printed as a whole number (the shared expression has no fractional result).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write     8..11  bytes-written result    12  one-character scratch
  ;;   16..63   scratch for int->text
  ;;   100      the expression "(1+3)*7" (7 bytes)
  ;;   128      " = "    200  `parse error - near operator "`    240  `"` newline
  ;;   250      the close-paren error text    310  the invalid-character text   (all end in a 0 byte)
  ;;   1024     operator stack (bytes)    1280  node stack (i32 indexes into the arena)
  ;;   2048     AST arena, 24 bytes a node: op i32 @0, left i32 @4, right i32 @8, value f64 @16
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $nops (mut i32) (i32.const 0))
  (global $nstak (mut i32) (i32.const 0))
  (global $nnodes (mut i32) (i32.const 0))
  (global $expect (mut i32) (i32.const 1)) ;; 1: state1 (a value or open paren), 0: state2 (an operator or close paren)
  (global $exprlen i32 (i32.const 7))

  (data (i32.const 100) "(1+3)*7")
  (data (i32.const 128) " = \00")
  (data (i32.const 200) "parse error - near operator \22\00")
  (data (i32.const 240) "\22\0a\00")
  (data (i32.const 250) "Error - no open parenthesis matches close parens.\0a\00")
  (data (i32.const 310) "Invalid character in expression\0a\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $put_range (param $p i32) (param $len i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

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

  ;; ---- precedences ----
  ;; used when comparing with the operator on the stack (index 1 of main_py's tuple)
  (func $stack_prec (param $op i32) (result i32)
    (if (result i32) (i32.eq (local.get $op) (i32.const 40))
      (then (i32.const 0))
      (else
        (if (result i32) (i32.or (i32.eq (local.get $op) (i32.const 43)) (i32.eq (local.get $op) (i32.const 45)))
          (then (i32.const 2))
          (else (i32.const 3))))))

  ;; the precedence an arriving operator reduces against (index 2 of main_py's tuple)
  (func $arrive_prec (param $op i32) (result i32)
    (if (result i32) (i32.eq (local.get $op) (i32.const 40))
      (then (i32.const 8))
      (else
        (if (result i32) (i32.or (i32.eq (local.get $op) (i32.const 43)) (i32.eq (local.get $op) (i32.const 45)))
          (then (i32.const 2))
          (else (i32.const 3))))))

  ;; ---- the AST arena ----
  (func $add_node (param $op i32) (param $left i32) (param $right i32) (param $val f64) (result i32)
    (local $a i32)
    (local.set $a (i32.add (i32.const 2048) (i32.mul (global.get $nnodes) (i32.const 24))))
    (i32.store (local.get $a) (local.get $op))
    (i32.store offset=4 (local.get $a) (local.get $left))
    (i32.store offset=8 (local.get $a) (local.get $right))
    (f64.store offset=16 (local.get $a) (local.get $val))
    (global.set $nnodes (i32.add (global.get $nnodes) (i32.const 1)))
    (i32.sub (global.get $nnodes) (i32.const 1)))

  (func $eval (param $idx i32) (result f64)
    (local $a i32) (local $op i32) (local $x f64) (local $y f64)
    (local.set $a (i32.add (i32.const 2048) (i32.mul (local.get $idx) (i32.const 24))))
    (local.set $op (i32.load (local.get $a)))
    (if (i32.eq (local.get $op) (i32.const 110)) ;; 'n'
      (then (return (f64.load offset=16 (local.get $a)))))
    (local.set $x (call $eval (i32.load offset=4 (local.get $a))))
    (local.set $y (call $eval (i32.load offset=8 (local.get $a))))
    (if (i32.eq (local.get $op) (i32.const 43)) (then (return (f64.add (local.get $x) (local.get $y)))))
    (if (i32.eq (local.get $op) (i32.const 45)) (then (return (f64.sub (local.get $x) (local.get $y)))))
    (if (i32.eq (local.get $op) (i32.const 42)) (then (return (f64.mul (local.get $x) (local.get $y)))))
    (f64.div (local.get $x) (local.get $y)))

  ;; ---- the parser (main_py's Yaccer) ----
  (func $syntax_err_range (param $p i32) (param $len i32)
    (call $put_cstr (i32.const 200))
    (call $put_range (local.get $p) (local.get $len))
    (call $put_cstr (i32.const 240)))

  (func $syntax_err (param $c i32)
    (i32.store8 (i32.const 12) (local.get $c))
    (call $syntax_err_range (i32.const 12) (i32.const 1)))

  (func $redeuce (param $precidence i32)
    (local $tail i32) (local $vl i32) (local $vr i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (global.get $nops)))
        (local.set $tail (i32.load8_u (i32.add (i32.const 1024) (i32.sub (global.get $nops) (i32.const 1)))))
        (br_if $done (i32.lt_s (call $stack_prec (local.get $tail)) (local.get $precidence)))
        (global.set $nops (i32.sub (global.get $nops) (i32.const 1)))
        (local.set $vr (i32.load (i32.add (i32.const 1280) (i32.shl (i32.sub (global.get $nstak) (i32.const 1)) (i32.const 2)))))
        (local.set $vl (i32.load (i32.add (i32.const 1280) (i32.shl (i32.sub (global.get $nstak) (i32.const 2)) (i32.const 2)))))
        (global.set $nstak (i32.sub (global.get $nstak) (i32.const 2)))
        (i32.store (i32.add (i32.const 1280) (i32.shl (global.get $nstak) (i32.const 2)))
          (call $add_node (local.get $tail) (local.get $vl) (local.get $vr) (f64.const 0)))
        (global.set $nstak (i32.add (global.get $nstak) (i32.const 1)))
        (br $next))))

  ;; a number (digits at memory p, length len)
  (func $v (param $p i32) (param $len i32)
    (local $i i32) (local $val f64)
    (if (i32.eqz (global.get $expect))
      (then (call $syntax_err_range (local.get $p) (local.get $len)) (return)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $val
          (f64.add (f64.mul (local.get $val) (f64.const 10))
            (f64.convert_i32_u (i32.sub (i32.load8_u (i32.add (local.get $p) (local.get $i))) (i32.const 48)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.store (i32.add (i32.const 1280) (i32.shl (global.get $nstak) (i32.const 2)))
      (call $add_node (i32.const 110) (i32.const 0) (i32.const 0) (local.get $val)))
    (global.set $nstak (i32.add (global.get $nstak) (i32.const 1)))
    (global.set $expect (i32.const 0)))

  (func $push_op (param $c i32)
    (call $redeuce (call $arrive_prec (local.get $c)))
    (i32.store8 (i32.add (i32.const 1024) (global.get $nops)) (local.get $c))
    (global.set $nops (i32.add (global.get $nops) (i32.const 1)))
    (global.set $expect (i32.const 1)))

  (func $o (param $c i32)
    (if (global.get $expect)
      (then (call $syntax_err (local.get $c)) (return)))
    (call $push_op (local.get $c)))

  (func $po (param $c i32)
    (if (i32.eqz (global.get $expect))
      (then (call $syntax_err (local.get $c)) (return)))
    (call $push_op (local.get $c)))

  (func $pc (param $c i32)
    (if (global.get $expect)
      (then (call $syntax_err (local.get $c)) (return)))
    (call $redeuce (i32.const 1))
    (if (i32.gt_s (global.get $nops) (i32.const 0))
      (then (global.set $nops (i32.sub (global.get $nops) (i32.const 1)))) ;; pop off open parenthesis
      (else (call $put_cstr (i32.const 250))))
    (global.set $expect (i32.const 0)))

  (func $end (result i32)
    (call $redeuce (i32.const 0))
    (global.set $nstak (i32.sub (global.get $nstak) (i32.const 1)))
    (i32.load (i32.add (i32.const 1280) (i32.shl (global.get $nstak) (i32.const 2)))))

  (func $lex (result i32)
    (local $i i32) (local $c i32) (local $bgn i32)
    (local.set $bgn (i32.const -1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $exprlen)))
        (local.set $c (i32.load8_u (i32.add (i32.const 100) (local.get $i))))
        (if (i32.or
              (i32.or
                (i32.or (i32.eq (local.get $c) (i32.const 40)) (i32.eq (local.get $c) (i32.const 41)))
                (i32.or (i32.eq (local.get $c) (i32.const 42)) (i32.eq (local.get $c) (i32.const 43))))
              (i32.or (i32.eq (local.get $c) (i32.const 45)) (i32.eq (local.get $c) (i32.const 47))))
          (then ;; one of + - / * ( )
            (if (i32.ge_s (local.get $bgn) (i32.const 0))
              (then
                (call $v (i32.add (i32.const 100) (local.get $bgn)) (i32.sub (local.get $i) (local.get $bgn)))
                (local.set $bgn (i32.const -1))))
            (if (i32.eq (local.get $c) (i32.const 40))
              (then (call $po (local.get $c)))
              (else
                (if (i32.eq (local.get $c) (i32.const 41))
                  (then (call $pc (local.get $c)))
                  (else (call $o (local.get $c)))))))
          (else
            (if (i32.or (i32.eq (local.get $c) (i32.const 32)) (i32.eq (local.get $c) (i32.const 9)))
              (then ;; space or tab
                (if (i32.ge_s (local.get $bgn) (i32.const 0))
                  (then
                    (call $v (i32.add (i32.const 100) (local.get $bgn)) (i32.sub (local.get $i) (local.get $bgn)))
                    (local.set $bgn (i32.const -1)))))
              (else
                (if (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
                  (then ;; a digit
                    (if (i32.lt_s (local.get $bgn) (i32.const 0))
                      (then (local.set $bgn (local.get $i)))))
                  (else
                    (call $put_cstr (i32.const 310))
                    (if (i32.ge_s (local.get $bgn) (i32.const 0))
                      (then
                        (call $v (i32.add (i32.const 100) (local.get $bgn)) (i32.sub (local.get $i) (local.get $bgn)))
                        (local.set $bgn (i32.const -1))))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (if (i32.ge_s (local.get $bgn) (i32.const 0))
      (then
        (call $v (i32.add (i32.const 100) (local.get $bgn)) (i32.sub (global.get $exprlen) (local.get $bgn)))))
    (call $end))

  (func (export "_start")
    (local $root i32)
    (local.set $root (call $lex))
    (call $put_range (i32.const 100) (global.get $exprlen))
    (call $put_cstr (i32.const 128))
    (call $put_int (i32.trunc_f64_s (call $eval (local.get $root))))
    (call $putc (i32.const 10))
    (call $flush)))
