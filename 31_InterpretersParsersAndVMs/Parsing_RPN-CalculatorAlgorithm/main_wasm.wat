;; Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Python's float repr: every value here has at most 13 decimals and is exact, so a float prints as its integer
;; part, '.', and the 13 decimals with the trailing zeros trimmed (at least one digit). x ^ n uses repeated
;; multiplication (n is a whole number). Tokens are whole numbers or one-character operators.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128..  the expression text
  ;;   1024..   the stack of f64         4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 128) "3 4 2 * 1 5 - 2 3 ^ ^ / +")
  (global $len i32 (i32.const 25))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_u64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $put_f64 (param $x f64)
    (local $ip i64) (local $fr i64) (local $n i32) (local $div i64) (local $i i32)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $x (f64.neg (local.get $x)))))
    (local.set $ip (i64.trunc_f64_u (local.get $x)))
    (call $put_u64 (local.get $ip))
    (call $putc (i32.const 46))
    (local.set $fr (i64.trunc_f64_u
      (f64.nearest (f64.mul (f64.sub (local.get $x) (f64.convert_i64_u (local.get $ip))) (f64.const 1e13)))))
    (local.set $n (i32.const 13))
    (block $trimmed
      (loop $trim
        (br_if $trimmed (i32.le_s (local.get $n) (i32.const 1)))
        (br_if $trimmed (i64.ne (i64.rem_u (local.get $fr) (i64.const 10)) (i64.const 0)))
        (local.set $fr (i64.div_u (local.get $fr) (i64.const 10)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $trim)))
    ;; div = 10^(n-1), then print n digits of fr, zero padded
    (local.set $div (i64.const 1))
    (local.set $i (i32.const 1))
    (block $pdone
      (loop $pow10
        (br_if $pdone (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $div (i64.mul (local.get $div) (i64.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pow10)))
    (local.set $i (i32.const 0))
    (block $ddone
      (loop $dig
        (br_if $ddone (i32.ge_s (local.get $i) (local.get $n)))
        (call $putc (i32.add (i32.const 48)
          (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $fr) (local.get $div)) (i64.const 10)))))
        (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $dig))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the stack of f64 (slot i at 1024 + 8 i) ----
  (func $slot (param $i i32) (result i32)
    (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3))))

  ;; b ^ n for a whole number n >= 0
  (func $ipow (param $b f64) (param $n f64) (result f64) (local $k i32) (local $r f64)
    (local.set $k (i32.trunc_f64_s (local.get $n)))
    (local.set $r (f64.const 1))
    (block $done
      (loop $again
        (br_if $done (i32.le_s (local.get $k) (i32.const 0)))
        (local.set $r (f64.mul (local.get $r) (local.get $b)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $again)))
    (local.get $r))

  (func $main (export "_start")
    (local $ptr i32) (local $end i32) (local $ts i32) (local $te i32) (local $c i32)
    (local $sp i32) (local $x f64) (local $y f64) (local $v f64) (local $i i32)
    (local.set $ptr (i32.const 128))
    (local.set $end (i32.add (i32.const 128) (global.get $len)))
    (block $all
      (loop $tokens
        (br_if $all (i32.ge_u (local.get $ptr) (local.get $end)))
        (local.set $ts (local.get $ptr))
        (block $found
          (loop $scan
            (br_if $found (i32.ge_u (local.get $ptr) (local.get $end)))
            (br_if $found (i32.eq (i32.load8_u (local.get $ptr)) (i32.const 32)))
            (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
            (br $scan)))
        (local.set $te (local.get $ptr))
        (local.set $ptr (i32.add (local.get $ptr) (i32.const 1)))
        (local.set $c (i32.load8_u (local.get $ts)))
        (if (i32.or
              (i32.and (i32.ge_u (local.get $c) (i32.const 48)) (i32.le_u (local.get $c) (i32.const 57)))
              (i32.gt_u (i32.sub (local.get $te) (local.get $ts)) (i32.const 1)))
          (then
            ;; number: whole digits
            (local.set $v (f64.const 0))
            (local.set $i (local.get $ts))
            (block $nd
              (loop $nl
                (br_if $nd (i32.ge_u (local.get $i) (local.get $te)))
                (local.set $v (f64.add (f64.mul (local.get $v) (f64.const 10))
                  (f64.convert_i32_u (i32.sub (i32.load8_u (local.get $i)) (i32.const 48)))))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (br $nl)))
            (f64.store (call $slot (local.get $sp)) (local.get $v))
            (local.set $sp (i32.add (local.get $sp) (i32.const 1))))
          (else
            (local.set $x (f64.load (call $slot (i32.sub (local.get $sp) (i32.const 1)))))
            (local.set $y (f64.load (call $slot (i32.sub (local.get $sp) (i32.const 2)))))
            (local.set $sp (i32.sub (local.get $sp) (i32.const 2)))
            (if (i32.eq (local.get $c) (i32.const 43)) (then (local.set $v (f64.add (local.get $y) (local.get $x)))))
            (if (i32.eq (local.get $c) (i32.const 45)) (then (local.set $v (f64.sub (local.get $y) (local.get $x)))))
            (if (i32.eq (local.get $c) (i32.const 42)) (then (local.set $v (f64.mul (local.get $y) (local.get $x)))))
            (if (i32.eq (local.get $c) (i32.const 47)) (then (local.set $v (f64.div (local.get $y) (local.get $x)))))
            (if (i32.eq (local.get $c) (i32.const 94)) (then (local.set $v (call $ipow (local.get $y) (local.get $x)))))
            (f64.store (call $slot (local.get $sp)) (local.get $v))
            (local.set $sp (i32.add (local.get $sp) (i32.const 1)))))
        ;; token, " [", the stack, "]\n"
        (local.set $i (local.get $ts))
        (block $td
          (loop $tl
            (br_if $td (i32.ge_u (local.get $i) (local.get $te)))
            (call $putc (i32.load8_u (local.get $i)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $tl)))
        (call $putc (i32.const 32))
        (call $putc (i32.const 91))
        (local.set $i (i32.const 0))
        (block $sd
          (loop $sl
            (br_if $sd (i32.ge_s (local.get $i) (local.get $sp)))
            (if (i32.gt_s (local.get $i) (i32.const 0))
              (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
            (call $put_f64 (f64.load (call $slot (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $sl)))
        (call $putc (i32.const 93))
        (call $putc (i32.const 10))
        (br $tokens)))
    (call $flush)))
