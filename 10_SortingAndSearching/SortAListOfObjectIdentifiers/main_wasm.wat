;; Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. fixed data
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; OID strings in 40-byte NUL-padded slots at 1024; index permutation (i32 x 6) at 2048
  (data (i32.const 1024)
    ;; 1.3.6.1.4.1.11.2.17.19.3.4.0.10
    "\31\2e\33\2e\36\2e\31\2e\34\2e\31\2e\31\31\2e\32\2e\31\37\2e\31\39\2e\33\2e\34\2e\30\2e\31\30\00\00\00\00\00\00\00\00\00"
    ;; 1.3.6.1.4.1.11.2.17.5.2.0.79
    "\31\2e\33\2e\36\2e\31\2e\34\2e\31\2e\31\31\2e\32\2e\31\37\2e\35\2e\32\2e\30\2e\37\39\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; 1.3.6.1.4.1.11.2.17.19.3.4.0.4
    "\31\2e\33\2e\36\2e\31\2e\34\2e\31\2e\31\31\2e\32\2e\31\37\2e\31\39\2e\33\2e\34\2e\30\2e\34\00\00\00\00\00\00\00\00\00\00"
    ;; 1.3.6.1.4.1.11150.3.4.0.1
    "\31\2e\33\2e\36\2e\31\2e\34\2e\31\2e\31\31\31\35\30\2e\33\2e\34\2e\30\2e\31\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; 1.3.6.1.4.1.11.2.17.19.3.4.0.1
    "\31\2e\33\2e\36\2e\31\2e\34\2e\31\2e\31\31\2e\32\2e\31\37\2e\31\39\2e\33\2e\34\2e\30\2e\31\00\00\00\00\00\00\00\00\00\00"
    ;; 1.3.6.1.4.1.11150.3.4.0
    "\31\2e\33\2e\36\2e\31\2e\34\2e\31\2e\31\31\31\35\30\2e\33\2e\34\2e\30\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")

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

  ;; print a NUL-terminated string
  (func $put_str (param $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $s))))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; 1 if the two NUL-terminated strings are equal
  (func $streq (param $a i32) (param $b i32) (result i32)
    (block $ne
      (loop $next
        (br_if $ne (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 1))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; print a non-negative f64 with up to 2 decimals, trailing zeros trimmed
  (func $put_f64 (param $v f64) (local $n i32)
    (local.set $n (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 100)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 100)))
    (if (i32.rem_u (local.get $n) (i32.const 100))
      (then
        (call $putc (i32.const 46)) ;; '.'
        (call $putc (i32.add (i32.const 48) (i32.div_u (i32.rem_u (local.get $n) (i32.const 100)) (i32.const 10))))
        (if (i32.rem_u (local.get $n) (i32.const 10))
          (then (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $slot (param $i i32) (result i32)
    (i32.add (i32.const 1024) (i32.mul (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 40))))

  ;; parse a decimal field at *$pp, advance *$pp past it
  (func $field (param $pp i32) (result i32) (local $p i32) (local $v i32)
    (local.set $p (i32.load (local.get $pp)))
    (block $done
      (loop $next
        (br_if $done (i32.or (i32.eqz (i32.load8_u (local.get $p))) (i32.eq (i32.load8_u (local.get $p)) (i32.const 46))))
        (local.set $v (i32.add (i32.mul (local.get $v) (i32.const 10)) (i32.sub (i32.load8_u (local.get $p)) (i32.const 48))))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next)))
    (i32.store (local.get $pp) (local.get $p))
    (local.get $v))

  ;; compare two OIDs field by field numerically: -1, 0, 1
  (func $cmp (param $a i32) (param $b i32) (result i32) (local $x i32) (local $y i32)
    (i32.store (i32.const 80) (local.get $a))
    (i32.store (i32.const 84) (local.get $b))
    (loop $next
      (local.set $x (call $field (i32.const 80)))
      (local.set $y (call $field (i32.const 84)))
      (if (i32.lt_u (local.get $x) (local.get $y)) (then (return (i32.const -1))))
      (if (i32.gt_u (local.get $x) (local.get $y)) (then (return (i32.const 1))))
      (local.set $a (i32.load (i32.const 80)))
      (local.set $b (i32.load (i32.const 84)))
      (if (i32.eqz (i32.load8_u (local.get $a)))
        (then (return (select (i32.const 0) (i32.const -1) (i32.eqz (i32.load8_u (local.get $b)))))))
      (if (i32.eqz (i32.load8_u (local.get $b))) (then (return (i32.const 1))))
      ;; skip the dots
      (i32.store (i32.const 80) (i32.add (local.get $a) (i32.const 1)))
      (i32.store (i32.const 84) (i32.add (local.get $b) (i32.const 1)))
      (br $next))
    (i32.const 0))

  (func (export "_start") (local $i i32) (local $j i32) (local $key i32)
    ;; identity permutation
    (block $d0 (loop $l0
      (br_if $d0 (i32.ge_s (local.get $i) (i32.const 6)))
      (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2))) (local.get $i))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l0)))
    ;; insertion sort of the permutation
    (local.set $i (i32.const 1))
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_s (local.get $i) (i32.const 6)))
      (local.set $key (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))))
      (local.set $j (i32.sub (local.get $i) (i32.const 1)))
      (block $d2 (loop $l2
        (br_if $d2 (i32.lt_s (local.get $j) (i32.const 0)))
        (br_if $d2 (i32.le_s (call $cmp (call $slot (local.get $j))
                                        (i32.add (i32.const 1024) (i32.mul (local.get $key) (i32.const 40)))) (i32.const 0)))
        (i32.store (i32.add (i32.const 2048) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))
                   (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2)))))
        (local.set $j (i32.sub (local.get $j) (i32.const 1)))
        (br $l2)))
      (i32.store (i32.add (i32.const 2048) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2))) (local.get $key))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1)))
    ;; print
    (local.set $i (i32.const 0))
    (block $d3 (loop $l3
      (br_if $d3 (i32.ge_s (local.get $i) (i32.const 6)))
      (call $put_str (call $slot (local.get $i)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l3)))
    (call $flush)))
