;; Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
;; Based on the Rosetta Code WebAssembly solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
;; Adapted: the RC solution calls a no-argument function, a two-argument function and a function through memory
;; addresses; the shared functions are defined here. WebAssembly has no optional, named or variadic arguments: the
;; caller passes the default, the arguments are in declaration order, and a variable number go through linear memory
;; (address and count). Function values are table indexes called with call_indirect; the closure of fun8 is its
;; environment address. WASI preview 1 for output.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory: 0..7 iovec, 8..11 result, 16..63 int scratch, 256.. variadic arguments, 512.. closure environment,
  ;;         1024.. strings, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "No arguments\n")                                  ;; 1024, 13
  (data (i32.const 1040) "One argument = ")                                 ;; 1040, 15
  (data (i32.const 1056) "One required argument = ")                        ;; 1056, 24
  (data (i32.const 1088) ", one optional argument = ")                     ;; 1088, 26
  (data (i32.const 1120) "Variable number of arguments = [")                ;; 1120, 32
  (data (i32.const 1160) "Hello")                                           ;; 1160, 5
  (data (i32.const 1168) "world")                                           ;; 1168, 5

  (table 1 funcref)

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
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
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

  ;; prints a non-negative f64 with its shortest decimal digits (enough for halves, as the task needs)
  (func $put_f64 (param $v f64) (local $ip f64) (local $k i32)
    (local.set $ip (f64.trunc (local.get $v)))
    (call $put_int (i32.trunc_f64_s (local.get $ip)))
    (local.set $v (f64.sub (local.get $v) (local.get $ip)))
    (if (f64.ne (local.get $v) (f64.const 0))
      (then
        (call $putc (i32.const 46))
        (block $done
          (loop $digit
            (br_if $done (i32.ge_u (local.get $k) (i32.const 6)))
            (local.set $v (f64.mul (local.get $v) (f64.const 10)))
            (local.set $ip (f64.trunc (local.get $v)))
            (call $putc (i32.add (i32.const 48) (i32.trunc_f64_s (local.get $ip))))
            (local.set $v (f64.sub (local.get $v) (local.get $ip)))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br_if $digit (f64.ne (local.get $v) (f64.const 0))))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the functions being called ----
  (func $fun1 (call $put_str (i32.const 1024) (i32.const 13)))

  (func $fun2 (param $i i32)
    (call $put_str (i32.const 1040) (i32.const 15))
    (call $put_int (local.get $i))
    (call $putc (i32.const 10)))

  (func $fun3 (param $i i32) (param $j i32)
    (call $put_str (i32.const 1056) (i32.const 24))
    (call $put_int (local.get $i))
    (call $put_str (i32.const 1088) (i32.const 26))
    (call $put_int (local.get $j))
    (call $putc (i32.const 10)))

  ;; variable number of arguments: address of an i32 array and its count
  (func $fun4 (param $p i32) (param $n i32) (local $k i32)
    (call $put_str (i32.const 1120) (i32.const 32))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (if (i32.gt_u (local.get $k) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_int (i32.load (i32.add (local.get $p) (i32.shl (local.get $k) (i32.const 2)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10)))

  (func $fun5 (param $i i32) (result i32) (i32.mul (local.get $i) (local.get $i)))

  ;; first-class function: a table index, called with call_indirect
  (func $fun6 (param $i i32) (param $f i32) (result i32)
    (call_indirect (param i32) (result i32) (local.get $i) (local.get $f)))

  (func $fun7 (param $i i32) (result f64)
    (f64.div (f64.convert_i32_s (local.get $i)) (f64.const 2)))

  ;; partial application: the "closure" is an environment record (string address and length) at 512
  (func $fun8 (param $p i32) (param $n i32) (result i32)
    (i32.store (i32.const 512) (local.get $p))
    (i32.store (i32.const 516) (local.get $n))
    (i32.const 512))
  (func $fun8_call (param $env i32) (param $p i32) (param $n i32)
    (call $put_str (i32.load (local.get $env)) (i32.load (i32.add (local.get $env) (i32.const 4))))
    (call $putc (i32.const 32))
    (call $put_str (local.get $p) (local.get $n))
    (call $putc (i32.const 10)))

  (func $main (export "_start") (local $b i32)
    (call $fun1)                                        ;; no arguments
    (call $fun2 (i32.const 2))                          ;; fixed number of arguments, one here
    (call $fun3 (i32.const 3) (i32.const 0))            ;; optional argument: the caller passes the default
    (i32.store (i32.const 256) (i32.const 4))           ;; variable number of arguments through memory
    (i32.store (i32.const 260) (i32.const 5))
    (i32.store (i32.const 264) (i32.const 6))
    (call $fun4 (i32.const 256) (i32.const 3))
    (call $fun3 (i32.const 7) (i32.const 8))            ;; no named arguments: declaration order
    (if (local.get $b)                                  ;; statement context ($b is 0)
      (then (call $fun1))
      (else (call $fun2 (i32.const 9))))
    ;; first class context within an expression
    (call $put_int (i32.add (i32.add (i32.const 1) (call $fun6 (i32.const 4) (i32.const 0))) (i32.const 3)))
    (call $putc (i32.const 10))
    (call $put_int (call $fun5 (i32.const 5)))          ;; obtaining return value
    (call $putc (i32.const 10))
    (call $put_int (i32.trunc_f64_s (f64.nearest (f64.const 2.6)))) ;; built-in instruction
    (call $putc (i32.const 10))
    (call $fun1)                                        ;; subroutine (no result)
    (call $put_f64 (call $fun7 (i32.const 11)))
    (call $putc (i32.const 10))
    (call $fun8_call (call $fun8 (i32.const 1160) (i32.const 5)) (i32.const 1168) (i32.const 5))
    (call $flush))

  (elem (i32.const 0) func $fun5))
