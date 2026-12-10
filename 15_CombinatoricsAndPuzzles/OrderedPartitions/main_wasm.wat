;; Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
;; Transliterated from main_kt.kt (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the permutation (i32 array)
  ;;   2048..   the block sizes of the two tests (i32 values)
  ;;   3000..   text   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $perm i32 (i32.const 1024))

  ;; test 1: sizes 2, 0, 2     test 2: sizes 1, 1, 1
  (data (i32.const 2048)
    "\02\00\00\00" "\00\00\00\00" "\02\00\00\00"
    "\01\00\00\00" "\01\00\00\00" "\01\00\00\00")

  (data (i32.const 3000) "Tests of the partitions function:\n")   ;; 34 bytes
  (data (i32.const 3040) "\npartitions([")                         ;; 13 bytes
  (data (i32.const 3060) "]) -> \n\n")                             ;; 8 bytes
  (data (i32.const 3080) "    [")                                  ;; 5 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- array access ----
  (func $get (param $i i32) (result i32)
    (i32.load (i32.add (global.get $perm) (i32.shl (local.get $i) (i32.const 2)))))

  (func $set (param $i i32) (param $v i32)
    (i32.store (i32.add (global.get $perm) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $swap (param $i i32) (param $j i32) (local $t i32)
    (local.set $t (call $get (local.get $i)))
    (call $set (local.get $i) (call $get (local.get $j)))
    (call $set (local.get $j) (local.get $t)))

  ;; ---- the algorithm ----
  ;; next permutation in lexicographic order; 0 after the last one
  (func $next_perm (param $size i32) (result i32) (local $k i32) (local $l i32) (local $m i32) (local $n i32)
    (local.set $k (i32.sub (local.get $size) (i32.const 2)))
    (block $found
      (loop $scan
        (br_if $found (i32.lt_s (local.get $k) (i32.const 0)))
        (br_if $found (i32.lt_s (call $get (local.get $k))
                                (call $get (i32.add (local.get $k) (i32.const 1)))))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $scan)))
    (if (i32.lt_s (local.get $k) (i32.const 0)) (then (return (i32.const 0))))
    (local.set $l (i32.sub (local.get $size) (i32.const 1)))
    (block $pick
      (loop $down
        (br_if $pick (i32.lt_s (call $get (local.get $k)) (call $get (local.get $l))))
        (local.set $l (i32.sub (local.get $l) (i32.const 1)))
        (br $down)))
    (call $swap (local.get $k) (local.get $l))
    (local.set $m (i32.add (local.get $k) (i32.const 1)))
    (local.set $n (i32.sub (local.get $size) (i32.const 1)))
    (block $done
      (loop $rev
        (br_if $done (i32.ge_s (local.get $m) (local.get $n)))
        (call $swap (local.get $m) (local.get $n))
        (local.set $m (i32.add (local.get $m) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $rev)))
    (i32.const 1))

  ;; 1 when perm[from .. from+size) is in non-decreasing order
  (func $is_monotonic (param $from i32) (param $size i32) (result i32) (local $i i32)
    (local.set $i (i32.add (local.get $from) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (i32.add (local.get $from) (local.get $size))))
        (if (i32.lt_s (call $get (local.get $i)) (call $get (i32.sub (local.get $i) (i32.const 1))))
          (then (return (i32.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 1))

  ;; prints "[a, b, c]" for perm[from .. from+size)
  (func $show_block (param $from i32) (param $size i32) (local $i i32)
    (call $putc (i32.const 91)) ;; '['
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $size)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
        (call $put_int (call $get (i32.add (local.get $from) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93))) ;; ']'

  ;; sizes: address of n i32 block sizes
  (func $partitions (param $sizes i32) (param $n i32)
    (local $total i32) (local $i i32) (local $sum i32) (local $valid i32) (local $s i32)
    ;; label: "\npartitions([2, 0, 2]) -> \n\n"
    (call $put_str (i32.const 3040) (i32.const 13))
    (block $ldone
      (loop $lnext
        (br_if $ldone (i32.ge_s (local.get $i) (local.get $n)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (local.set $s (i32.load (i32.add (local.get $sizes) (i32.shl (local.get $i) (i32.const 2)))))
        (call $put_int (local.get $s))
        (local.set $total (i32.add (local.get $total) (local.get $s)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lnext)))
    (call $put_str (i32.const 3060) (i32.const 8))
    ;; perm = 1..total
    (local.set $i (i32.const 0))
    (block $idone
      (loop $inext
        (br_if $idone (i32.ge_s (local.get $i) (local.get $total)))
        (call $set (local.get $i) (i32.add (local.get $i) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $inext)))
    ;; do { ... } while (next_perm)
    (loop $perms
      (local.set $valid (i32.const 1))
      (local.set $sum (i32.const 0))
      (local.set $i (i32.const 0))
      (block $vdone
        (loop $vnext
          (br_if $vdone (i32.ge_s (local.get $i) (local.get $n)))
          (local.set $s (i32.load (i32.add (local.get $sizes) (i32.shl (local.get $i) (i32.const 2)))))
          (if (i32.eqz (call $is_monotonic (local.get $sum) (local.get $s)))
            (then (local.set $valid (i32.const 0)) (br $vdone)))
          (local.set $sum (i32.add (local.get $sum) (local.get $s)))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $vnext)))
      (if (local.get $valid)
        (then
          (call $put_str (i32.const 3080) (i32.const 5))
          (local.set $sum (i32.const 0))
          (local.set $i (i32.const 0))
          (block $rdone
            (loop $rnext
              (br_if $rdone (i32.ge_s (local.get $i) (local.get $n)))
              (if (i32.gt_s (local.get $i) (i32.const 0))
                (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
              (local.set $s (i32.load (i32.add (local.get $sizes) (i32.shl (local.get $i) (i32.const 2)))))
              (call $show_block (local.get $sum) (local.get $s))
              (local.set $sum (i32.add (local.get $sum) (local.get $s)))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $rnext)))
          (call $putc (i32.const 93))
          (call $putc (i32.const 10))))
      (br_if $perms (call $next_perm (local.get $total)))))

  (func (export "_start")
    (call $put_str (i32.const 3000) (i32.const 34))
    (call $partitions (i32.const 2048) (i32.const 3))
    (call $partitions (i32.const 2060) (i32.const 3))
    (call $flush)))
