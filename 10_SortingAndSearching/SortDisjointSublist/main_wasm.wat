;; Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (global $out (mut i32) (i32.const 4096))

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

  ;; write the len bytes at ptr to the output buffer
  (func $put_str (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; 1024.. = values (7 6 5 4 3 2 1 0), 1100.. = indices (6 1 7)
  (data (i32.const 1024) "\07\00\00\00" "\06\00\00\00" "\05\00\00\00" "\04\00\00\00"
                         "\03\00\00\00" "\02\00\00\00" "\01\00\00\00" "\00\00\00\00")
  (data (i32.const 1100) "\06\00\00\00" "\01\00\00\00" "\07\00\00\00")
  ;; 1200.. = scratch copy of the selected values

  (func $ld (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))
  (func $st (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; insertion sort of n i32 values at base
  (func $isort (param $base i32) (param $n i32) (local $i i32) (local $j i32) (local $key i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $key (call $ld (local.get $base) (local.get $i)))
        (local.set $j (local.get $i))
        (block $idone
          (loop $inner
            (br_if $idone (i32.eqz (local.get $j)))
            (br_if $idone (i32.le_s (call $ld (local.get $base) (i32.sub (local.get $j) (i32.const 1))) (local.get $key)))
            (call $st (local.get $base) (local.get $j) (call $ld (local.get $base) (i32.sub (local.get $j) (i32.const 1))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (call $st (local.get $base) (local.get $j) (local.get $key))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  (func (export "_start") (local $k i32)
    ;; sort the indices, then extract, sort and put back the values
    (call $isort (i32.const 1100) (i32.const 3))
    (loop $ex
      (call $st (i32.const 1200) (local.get $k) (call $ld (i32.const 1024) (call $ld (i32.const 1100) (local.get $k))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $ex (i32.lt_u (local.get $k) (i32.const 3))))
    (call $isort (i32.const 1200) (i32.const 3))
    (local.set $k (i32.const 0))
    (loop $pb
      (call $st (i32.const 1024) (call $ld (i32.const 1100) (local.get $k)) (call $ld (i32.const 1200) (local.get $k)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $pb (i32.lt_u (local.get $k) (i32.const 3))))
    (call $putc (i32.const 91))
    (local.set $k (i32.const 0))
    (loop $pr
      (if (i32.gt_u (local.get $k) (i32.const 0))
        (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
      (call $put_int (call $ld (i32.const 1024) (local.get $k)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $pr (i32.lt_u (local.get $k) (i32.const 8))))
    (call $putc (i32.const 93)) (call $putc (i32.const 10))
    (call $flush)))
