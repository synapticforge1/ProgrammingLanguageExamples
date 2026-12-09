;; Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 array
  ;;   2048..   algorithm scratch       3072.. string constants
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 6))
  (global $state (mut i64) (i64.const 12345))

  ;; 4, 2, 5, 1, 3, 2
  (data (i32.const 1024)
    "\04\00\00\00" "\02\00\00\00" "\05\00\00\00" "\01\00\00\00" "\03\00\00\00" "\02\00\00\00")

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

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- array access ----
  (func $get (param $i i32) (result i32)
    (i32.load (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2)))))

  (func $set (param $i i32) (param $v i32)
    (i32.store (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $print_array (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 32)))) ;; ' '
        (call $put_int (call $get (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))) ;; '\n'

  ;; ---- deterministic LCG shared by every language version ----
  (func $rnd (result i32)
    (global.set $state
      (i64.rem_u
        (i64.add (i64.mul (global.get $state) (i64.const 1664525)) (i64.const 1013904223))
        (i64.const 4294967296)))
    (i32.wrap_i64 (i64.shr_u (global.get $state) (i64.const 16))))

  (func $is_sorted (result i32) (local $i i32)
    (local.set $i (i32.const 1))
    (block $done (loop $next
      (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
      (if (i32.lt_s (call $get (local.get $i)) (call $get (i32.sub (local.get $i) (i32.const 1))))
        (then (return (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $next)))
    (i32.const 1))

  (func $shuffle (local $i i32) (local $j i32) (local $t i32)
    (local.set $i (i32.sub (global.get $count) (i32.const 1)))
    (block $done (loop $next
      (br_if $done (i32.lt_s (local.get $i) (i32.const 1)))
      (local.set $j (i32.rem_u (call $rnd) (i32.add (local.get $i) (i32.const 1))))
      (local.set $t (call $get (local.get $i)))
      (call $set (local.get $i) (call $get (local.get $j)))
      (call $set (local.get $j) (local.get $t))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br $next))))

  (func $bogosort (result i32) (local $c i32)
    (block $done (loop $next
      (br_if $done (call $is_sorted))
      (call $shuffle)
      (local.set $c (i32.add (local.get $c) (i32.const 1)))
      (br $next)))
    (local.get $c))

  (func (export "_start") (local $c i32)
    (call $print_array)
    (local.set $c (call $bogosort))
    (call $print_array)
    (call $flush)))
