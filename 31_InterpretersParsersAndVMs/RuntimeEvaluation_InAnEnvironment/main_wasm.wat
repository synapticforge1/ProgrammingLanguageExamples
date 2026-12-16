;; Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
;; (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   2048     the expression text "2 ** x" (6 bytes, then a 0 byte)
  ;;   2064     the name "x" (1 byte)
  ;;   2080     the environment: one binding of 12 bytes = name pointer, name length, value (i32 each)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $pos (mut i32) (i32.const 0))
  (global $src i32 (i32.const 2048))
  (global $env i32 (i32.const 2080))
  (global $env_len i32 (i32.const 1))

  (data (i32.const 2048) "2 ** x\00")
  (data (i32.const 2064) "x")
  ;; the binding for x: name at 2064, length 1, value 0 (set before each evaluation)
  (data (i32.const 2080) "\10\08\00\00" "\01\00\00\00" "\00\00\00\00")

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
  ;; current character of the expression (0 at the end)
  (func $cur (result i32)
    (i32.load8_u (i32.add (global.get $src) (global.get $pos))))

  (func $is_digit (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57))))

  (func $is_alpha (param $c i32) (result i32)
    (i32.or
      (i32.or
        (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
        (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122))))
      (i32.eq (local.get $c) (i32.const 95))))

  (func $skip
    (block $done
      (loop $next
        (br_if $done (i32.ne (call $cur) (i32.const 32)))
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (br $next))))

  ;; look up the identifier at src[start .. start+len) in the environment
  (func $lookup (param $start i32) (param $len i32) (result i32)
    (local $i i32) (local $b i32) (local $j i32) (local $same i32)
    (block $notfound
      (loop $each
        (br_if $notfound (i32.ge_u (local.get $i) (global.get $env_len)))
        (local.set $b (i32.add (global.get $env) (i32.mul (local.get $i) (i32.const 12))))
        (if (i32.eq (i32.load (i32.add (local.get $b) (i32.const 4))) (local.get $len))
          (then
            (local.set $same (i32.const 1))
            (local.set $j (i32.const 0))
            (block $cmp_done
              (loop $cmp
                (br_if $cmp_done (i32.ge_u (local.get $j) (local.get $len)))
                (if (i32.ne
                      (i32.load8_u (i32.add (i32.load (local.get $b)) (local.get $j)))
                      (i32.load8_u (i32.add (i32.add (global.get $src) (local.get $start)) (local.get $j))))
                  (then (local.set $same (i32.const 0))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br $cmp)))
            (if (local.get $same)
              (then (return (i32.load (i32.add (local.get $b) (i32.const 8))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $each)))
    unreachable) ;; unbound name

  (func $parse_atom (result i32)
    (local $v i32) (local $start i32)
    (call $skip)
    (if (call $is_digit (call $cur))
      (then
        (loop $digits
          (local.set $v
            (i32.add (i32.mul (local.get $v) (i32.const 10))
                     (i32.sub (call $cur) (i32.const 48))))
          (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
          (br_if $digits (call $is_digit (call $cur))))
        (return (local.get $v))))
    (if (call $is_alpha (call $cur))
      (then
        (local.set $start (global.get $pos))
        (loop $name
          (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
          (br_if $name (i32.or (call $is_alpha (call $cur)) (call $is_digit (call $cur)))))
        (return (call $lookup (local.get $start) (i32.sub (global.get $pos) (local.get $start))))))
    (if (i32.eq (call $cur) (i32.const 40)) ;; '('
      (then
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (local.set $v (call $parse_power))
        (call $skip)
        (if (i32.ne (call $cur) (i32.const 41)) (then unreachable)) ;; expected )
        (global.set $pos (i32.add (global.get $pos) (i32.const 1)))
        (return (local.get $v))))
    unreachable) ;; syntax error

  ;; power := atom [ "**" power ]   (right associative)
  (func $parse_power (result i32)
    (local $base i32) (local $e i32) (local $r i32)
    (local.set $base (call $parse_atom))
    (call $skip)
    (if (i32.and
          (i32.eq (call $cur) (i32.const 42))
          (i32.eq (i32.load8_u (i32.add (i32.add (global.get $src) (global.get $pos)) (i32.const 1)))
                  (i32.const 42)))
      (then
        (global.set $pos (i32.add (global.get $pos) (i32.const 2)))
        (local.set $e (call $parse_power))
        (local.set $r (i32.const 1))
        (block $done
          (loop $mul
            (br_if $done (i32.eqz (local.get $e)))
            (local.set $r (i32.mul (local.get $r) (local.get $base)))
            (local.set $e (i32.sub (local.get $e) (i32.const 1)))
            (br $mul)))
        (return (local.get $r))))
    (local.get $base))

  ;; evaluate the expression with x bound to $x
  (func $eval_in (param $x i32) (result i32)
    (local $v i32)
    (i32.store (i32.add (global.get $env) (i32.const 8)) (local.get $x))
    (global.set $pos (i32.const 0))
    (local.set $v (call $parse_power))
    (call $skip)
    (if (i32.ne (call $cur) (i32.const 0)) (then unreachable)) ;; trailing input
    (local.get $v))

  (func $eval_with_x (param $a i32) (param $b i32) (result i32)
    (local $atb i32)
    (local.set $atb (call $eval_in (local.get $b)))
    (i32.sub (local.get $atb) (call $eval_in (local.get $a))))

  (func $main (export "_start")
    (call $put_int (call $eval_with_x (i32.const 3) (i32.const 5)))
    (call $putc (i32.const 10))
    (call $flush)))
