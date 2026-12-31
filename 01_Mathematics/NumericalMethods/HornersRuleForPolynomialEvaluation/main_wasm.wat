;; Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 coefficients
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; -19, 7, -4, 6  as little-endian i32 values
  (data (i32.const 1024)
    "\ed\ff\ff\ff" "\07\00\00\00" "\fc\ff\ff\ff" "\06\00\00\00")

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

  ;; ---- the algorithm: $coeffs is the address of $count i32 values, lowest power first ----
  (func $horner (param $coeffs i32) (param $count i32) (param $x i32) (result i32)
    (local $acc i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $count)))
        (local.set $count (i32.sub (local.get $count) (i32.const 1)))
        (local.set $acc
          (i32.add
            (i32.mul (local.get $acc) (local.get $x))
            (i32.load (i32.add (local.get $coeffs) (i32.shl (local.get $count) (i32.const 2))))))
        (br $next)))
    (local.get $acc))

  (func (export "_start")
    (call $put_int (call $horner (i32.const 1024) (i32.const 4) (i32.const 3)))
    (call $putc (i32.const 10)) ;; '\n'
    (call $flush)))
