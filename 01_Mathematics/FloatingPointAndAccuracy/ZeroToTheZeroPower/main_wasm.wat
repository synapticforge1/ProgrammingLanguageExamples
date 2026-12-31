;; Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. WebAssembly has no
;; pow instruction: a float or int base uses $pow, a loop of multiplications for an integer exponent (as C's pow(x, 0)
;; it gives 1.0); a Decimal base is an "exception" on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   256..    six labels, 8 bytes each, NUL-terminated: 0, 0.0, 0, 0, -0.0, -0.0
  ;;   320..    six kind bytes (1 = Decimal)       328..  six f64 values 0, 0, 0, 0, -0.0, -0.0
  ;;   400.. " ** "   416.. " =   "   432.. "<Exception raised>" (18 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 256) "0\00\00\00\00\00\00\00" "0.0\00\00\00\00\00" "0\00\00\00\00\00\00\00"
                        "0\00\00\00\00\00\00\00" "-0.0\00\00\00\00" "-0.0\00\00\00\00")
  (data (i32.const 320) "\00\00\01\00\00\01")
  (data (i32.const 328)
    "\00\00\00\00\00\00\00\00" "\00\00\00\00\00\00\00\00" "\00\00\00\00\00\00\00\00"
    "\00\00\00\00\00\00\00\00" "\00\00\00\00\00\00\00\80" "\00\00\00\00\00\00\00\80")
  (data (i32.const 400) " ** ")
  (data (i32.const 416) " =   ")
  (data (i32.const 432) "<Exception raised>")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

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

  (func $put_mem (param $p i32) (param $n i32) (local $k i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $k))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next))))

  (func $put_spaces (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.le_s (local.get $n) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $strlen (param $p i32) (result i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $p) (local.get $n)))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (local.get $n))

  ;; a label padded on the left to 5 columns (Python {i:>5})
  (func $put_label_right_aligned (param $p i32) (local $n i32)
    (local.set $n (call $strlen (local.get $p)))
    (call $put_spaces (i32.sub (i32.const 5) (local.get $n)))
    (call $put_mem (local.get $p) (local.get $n)))

  ;; a label padded on the right to 5 columns (Python {j:<5})
  (func $put_label_left_aligned (param $p i32) (local $n i32)
    (local.set $n (call $strlen (local.get $p)))
    (call $put_mem (local.get $p) (local.get $n))
    (call $put_spaces (i32.sub (i32.const 5) (local.get $n))))

  ;; "%.1f" of a non-negative value
  (func $put_fixed1 (param $x f64) (local $t i32)
    (local.set $t (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 10)))))
    (call $put_int (i32.div_u (local.get $t) (i32.const 10)))
    (call $putc (i32.const 46))
    (call $put_int (i32.rem_u (local.get $t) (i32.const 10))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; x ** y for an integer-valued y: repeated multiplication (y = 0 gives 1.0)
  (func $pow (param $x f64) (param $y f64) (result f64) (local $n i32) (local $r f64)
    (local.set $n (i32.trunc_f64_s (f64.abs (local.get $y))))
    (local.set $r (f64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (local.set $r (f64.mul (local.get $r) (local.get $x)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next)))
    (if (f64.lt (local.get $y) (f64.const 0))
      (then (local.set $r (f64.div (f64.const 1) (local.get $r)))))
    (local.get $r))

  (func (export "_start") (local $i i32) (local $j i32) (local $b f64) (local $e f64)
    (block $rows_done
      (loop $rows
        (br_if $rows_done (i32.ge_u (local.get $i) (i32.const 6)))
        (local.set $j (i32.const 0))
        (block $cols_done
          (loop $cols
            (br_if $cols_done (i32.ge_u (local.get $j) (i32.const 6)))
            (local.set $b (f64.load (i32.add (i32.const 328) (i32.shl (local.get $i) (i32.const 3)))))
            (local.set $e (f64.load (i32.add (i32.const 328) (i32.shl (local.get $j) (i32.const 3)))))
            (call $put_label_right_aligned (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 3))))
            (call $put_mem (i32.const 400) (i32.const 4))
            (call $put_label_left_aligned (i32.add (i32.const 256) (i32.shl (local.get $j) (i32.const 3))))
            (call $put_mem (i32.const 416) (i32.const 5))
            (if (i32.load8_u (i32.add (i32.const 320) (local.get $i)))
              (then
                ;; Decimal base: 0 ** 0 raises, anything else prints 0
                (if (i32.and (f64.eq (local.get $b) (f64.const 0))
                             (i32.eqz (i32.trunc_f64_s (local.get $e))))
                  (then (call $put_mem (i32.const 432) (i32.const 18)))
                  (else (call $putc (i32.const 48)))))
              (else
                (call $put_fixed1 (call $pow (local.get $b) (local.get $e)))))
            (call $putc (i32.const 10))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cols)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $rows)))
    (call $flush)))
