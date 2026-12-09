;; Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the i32 array
  ;;   4096..   output buffer (flushed once at the end)   16384.. bump heap for temp arrays
  (global $out (mut i32) (i32.const 4096))
  (global $heap (mut i32) (i32.const 16384))
  (global $arr i32 (i32.const 1024))
  (global $count i32 (i32.const 10))

  ;; 4, 65, 2, -31, 0, 99, 2, 83, 782, 1  as little-endian i32 values
  (data (i32.const 1024)
    "\04\00\00\00" "\41\00\00\00" "\02\00\00\00" "\e1\ff\ff\ff" "\00\00\00\00"
    "\63\00\00\00" "\02\00\00\00" "\53\00\00\00" "\0e\03\00\00" "\01\00\00\00")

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

  (func $print_array (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 32)))) ;; ' '
        (call $put_int (i32.load (i32.add (global.get $arr) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10))) ;; newline

  ;; ---- the algorithm ----
  (func $patience_sort (param $a i32) (param $n i32)
    (local $piles i32) (local $cnt i32) (local $np i32) (local $i i32) (local $x i32) (local $p i32) (local $best i32) (local $q i32)
        (local.set $piles (global.get $heap))
        (global.set $heap (i32.add (global.get $heap) (i32.shl (i32.mul (local.get $n) (local.get $n)) (i32.const 2))))
        (local.set $cnt (global.get $heap))
        (global.set $heap (i32.add (global.get $heap) (i32.shl (local.get $n) (i32.const 2))))
        (local.set $np (i32.const 0))
        (local.set $i (i32.const 0))
        (block $b0
          (loop $l0
            (br_if $b0 (i32.eqz (i32.lt_s (local.get $i) (local.get $n))))
                (local.set $x (i32.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2)))))
                (local.set $p (i32.const 0))
                (block $b1
                  (loop $l1
                    (br_if $b1 (i32.eqz (if (result i32) (i32.lt_s (local.get $p) (local.get $np)) (then (i32.lt_s (i32.load (i32.add (local.get $piles) (i32.shl (i32.sub (i32.add (i32.mul (local.get $p) (local.get $n)) (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $p) (i32.const 2))))) (i32.const 1)) (i32.const 2)))) (local.get $x))) (else (i32.const 0)))))
                        (local.set $p (i32.add (local.get $p) (i32.const 1)))
                    (br $l1)))
                (i32.store (i32.add (local.get $piles) (i32.shl (i32.add (i32.mul (local.get $p) (local.get $n)) (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $p) (i32.const 2))))) (i32.const 2))) (local.get $x))
                (i32.store (i32.add (local.get $cnt) (i32.shl (local.get $p) (i32.const 2))) (i32.add (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $p) (i32.const 2)))) (i32.const 1)))
                (if (i32.eq (local.get $p) (local.get $np))
                  (then
                        (local.set $np (i32.add (local.get $np) (i32.const 1)))
                  ))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l0)))
        (local.set $i (i32.const 0))
        (block $b2
          (loop $l2
            (br_if $b2 (i32.eqz (i32.lt_s (local.get $i) (local.get $n))))
                (local.set $best (i32.sub (i32.const 0) (i32.const 1)))
                (local.set $q (i32.const 0))
                (block $b3
                  (loop $l3
                    (br_if $b3 (i32.eqz (i32.lt_s (local.get $q) (local.get $np))))
                        (if (if (result i32) (i32.gt_s (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $q) (i32.const 2)))) (i32.const 0)) (then (if (result i32) (i32.lt_s (local.get $best) (i32.const 0)) (then (i32.const 1)) (else (i32.lt_s (i32.load (i32.add (local.get $piles) (i32.shl (i32.sub (i32.add (i32.mul (local.get $q) (local.get $n)) (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $q) (i32.const 2))))) (i32.const 1)) (i32.const 2)))) (i32.load (i32.add (local.get $piles) (i32.shl (i32.sub (i32.add (i32.mul (local.get $best) (local.get $n)) (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $best) (i32.const 2))))) (i32.const 1)) (i32.const 2)))))))) (else (i32.const 0)))
                          (then
                                (local.set $best (local.get $q))
                          ))
                        (local.set $q (i32.add (local.get $q) (i32.const 1)))
                    (br $l3)))
                (i32.store (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2))) (i32.load (i32.add (local.get $piles) (i32.shl (i32.sub (i32.add (i32.mul (local.get $best) (local.get $n)) (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $best) (i32.const 2))))) (i32.const 1)) (i32.const 2)))))
                (i32.store (i32.add (local.get $cnt) (i32.shl (local.get $best) (i32.const 2))) (i32.sub (i32.load (i32.add (local.get $cnt) (i32.shl (local.get $best) (i32.const 2)))) (i32.const 1)))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l2))))

  (func (export "_start")
    (call $print_array)
    (call $patience_sort (global.get $arr) (global.get $count))
    (call $print_array)
    (call $flush)))
