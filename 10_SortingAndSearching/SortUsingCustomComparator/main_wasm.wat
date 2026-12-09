;; Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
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

  ;; word text, then (ptr,len) records at 1024 in the original order:
  ;; Here are some sample strings to be sorted
  (data (i32.const 2000) "Herearesomesamplestringstobesorted")
  (data (i32.const 1024) "\d0\07\00\00\04\00\00\00\d4\07\00\00\03\00\00\00\d7\07\00\00\04\00\00\00\db\07\00\00\06\00\00\00\e1\07\00\00\07\00\00\00\e8\07\00\00\02\00\00\00\ea\07\00\00\02\00\00\00\ec\07\00\00\06\00\00\00")

  (func $lower (param $c i32) (result i32)
    (if (result i32) (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90)))
      (then (i32.add (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  ;; custom comparator on records at addresses a, b:
  ;; descending length, then ascending case-insensitive. Returns >0 when a must come after b.
  (func $mycmp (param $a i32) (param $b i32) (result i32)
    (local $la i32) (local $lb i32) (local $pa i32) (local $pb i32) (local $i i32) (local $ca i32) (local $cb i32)
    (local.set $la (i32.load offset=4 (local.get $a)))
    (local.set $lb (i32.load offset=4 (local.get $b)))
    (if (i32.ne (local.get $la) (local.get $lb))
      (then (return (i32.sub (local.get $lb) (local.get $la)))))
    (local.set $pa (i32.load (local.get $a)))
    (local.set $pb (i32.load (local.get $b)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $la)))
        (local.set $ca (call $lower (i32.load8_u (i32.add (local.get $pa) (local.get $i)))))
        (local.set $cb (call $lower (i32.load8_u (i32.add (local.get $pb) (local.get $i)))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (i32.sub (local.get $ca) (local.get $cb)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; insertion sort of the 8 records using $mycmp (key is parked at 1200)
  (func $sort (local $i i32) (local $j i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $i) (i32.const 8)))
        (i64.store (i32.const 1200) (i64.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $j (local.get $i))
        (block $idone
          (loop $inner
            (br_if $idone (i32.eqz (local.get $j)))
            (br_if $idone (i32.le_s
              (call $mycmp (i32.add (i32.const 1024) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 3))) (i32.const 1200))
              (i32.const 0)))
            (i64.store (i32.add (i32.const 1024) (i32.shl (local.get $j) (i32.const 3)))
              (i64.load (i32.add (i32.const 1024) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 3)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (i64.store (i32.add (i32.const 1024) (i32.shl (local.get $j) (i32.const 3))) (i64.load (i32.const 1200)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  (func (export "_start") (local $i i32) (local $a i32)
    (call $sort)
    (loop $l
      (local.set $a (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 3))))
      (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $putc (i32.const 32))))
      (call $put_str (i32.load (local.get $a)) (i32.load offset=4 (local.get $a)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 8))))
    (call $putc (i32.const 10))
    (call $flush)))
