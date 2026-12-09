;; Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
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

  ;; strings
  (data (i32.const 2000) "UKUSLondonNew YorkBirmingham")
  (data (i32.const 2100) "Original:\0a")             ;; 10 bytes
  (data (i32.const 2120) "When sorted by city:\0a")   ;; 21 bytes
  (data (i32.const 2150) "When sorted by country:\0a") ;; 24 bytes
  ;; records at 1024, 16 bytes each: country ptr, country len, city ptr, city len
  ;; (UK London) (US New York) (US Birmingham) (UK Birmingham)
  (data (i32.const 1024) "\d0\07\00\00" "\02\00\00\00" "\d4\07\00\00" "\06\00\00\00" "\d2\07\00\00" "\02\00\00\00" "\da\07\00\00" "\08\00\00\00" "\d2\07\00\00" "\02\00\00\00" "\e2\07\00\00" "\0a\00\00\00" "\d0\07\00\00" "\02\00\00\00" "\e2\07\00\00" "\0a\00\00\00")
  ;; order array (4 x i32) at 1200

  ;; compare strings: <0, 0, >0
  (func $strcmp (param $a i32) (param $al i32) (param $b i32) (param $bl i32) (result i32)
    (local $i i32) (local $ca i32) (local $cb i32)
    (block $done
      (loop $next
        (br_if $done (i32.or (i32.ge_u (local.get $i) (local.get $al)) (i32.ge_u (local.get $i) (local.get $bl))))
        (local.set $ca (i32.load8_u (i32.add (local.get $a) (local.get $i))))
        (local.set $cb (i32.load8_u (i32.add (local.get $b) (local.get $i))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (i32.sub (local.get $ca) (local.get $cb)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.sub (local.get $al) (local.get $bl)))

  (func $rec (param $idx i32) (param $field i32) (result i32)
    (i32.load (i32.add (i32.const 1024) (i32.add (i32.shl (local.get $idx) (i32.const 4)) (i32.shl (local.get $field) (i32.const 2))))))

  ;; compare records x and y on key (0 = country, 1 = city)
  (func $keycmp (param $x i32) (param $y i32) (param $key i32) (result i32)
    (local $f i32)
    (local.set $f (i32.shl (local.get $key) (i32.const 1)))
    (call $strcmp
      (call $rec (local.get $x) (local.get $f)) (call $rec (local.get $x) (i32.add (local.get $f) (i32.const 1)))
      (call $rec (local.get $y) (local.get $f)) (call $rec (local.get $y) (i32.add (local.get $f) (i32.const 1)))))

  (func $ord (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 1200) (i32.shl (local.get $i) (i32.const 2)))))

  ;; reset order to 0..3
  (func $reset (local $i i32)
    (loop $l
      (i32.store (i32.add (i32.const 1200) (i32.shl (local.get $i) (i32.const 2))) (local.get $i))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 4)))))

  ;; stable insertion sort of the order array: moves an element only past strictly greater ones
  (func $sort (param $key i32) (local $i i32) (local $j i32) (local $k i32)
    (local.set $i (i32.const 1))
    (block $done
      (loop $outer
        (br_if $done (i32.ge_u (local.get $i) (i32.const 4)))
        (local.set $k (call $ord (local.get $i)))
        (local.set $j (local.get $i))
        (block $idone
          (loop $inner
            (br_if $idone (i32.eqz (local.get $j)))
            (br_if $idone (i32.le_s (call $keycmp (call $ord (i32.sub (local.get $j) (i32.const 1))) (local.get $k) (local.get $key)) (i32.const 0)))
            (i32.store (i32.add (i32.const 1200) (i32.shl (local.get $j) (i32.const 2))) (call $ord (i32.sub (local.get $j) (i32.const 1))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (i32.store (i32.add (i32.const 1200) (i32.shl (local.get $j) (i32.const 2))) (local.get $k))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer))))

  (func $show (param $title i32) (param $len i32) (local $i i32) (local $r i32)
    (call $put_str (local.get $title) (local.get $len))
    (loop $l
      (local.set $r (call $ord (local.get $i)))
      (call $put_str (call $rec (local.get $r) (i32.const 0)) (call $rec (local.get $r) (i32.const 1)))
      (call $putc (i32.const 32))
      (call $put_str (call $rec (local.get $r) (i32.const 2)) (call $rec (local.get $r) (i32.const 3)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 4)))))

  (func (export "_start")
    (call $reset)
    (call $show (i32.const 2100) (i32.const 10))
    (call $putc (i32.const 10))
    (call $reset) (call $sort (i32.const 1))
    (call $show (i32.const 2120) (i32.const 21))
    (call $putc (i32.const 10))
    (call $reset) (call $sort (i32.const 0))
    (call $show (i32.const 2150) (i32.const 24))
    (call $flush)))
