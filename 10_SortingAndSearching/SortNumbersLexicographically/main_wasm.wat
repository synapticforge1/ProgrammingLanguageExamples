;; Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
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

  ;; Memory: 1024.. = the numbers (i32), 2048.. = scratch string A, 2112.. = scratch string B
  (data (i32.const 3000) "In lexicographical order:\0a\0a")
  ;; test values 0, 5, 13, 21, -22
  (data (i32.const 3100) "\00\00\00\00" "\05\00\00\00" "\0d\00\00\00" "\15\00\00\00" "\ea\ff\ff\ff")

  ;; decimal text of v at dst; returns length
  (func $itoa (param $v i32) (param $dst i32) (result i32)
    (local $len i32) (local $p i32) (local $tmp i32) (local $i i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (i32.store8 (local.get $dst) (i32.const 45))
        (local.set $len (i32.const 1))
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
    (local.set $p (i32.const 2300))
    (loop $d
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $d (i32.ne (local.get $v) (i32.const 0))))
    (loop $c
      (i32.store8 (i32.add (local.get $dst) (local.get $len)) (i32.load8_u (local.get $p)))
      (local.set $len (i32.add (local.get $len) (i32.const 1)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $c (i32.lt_u (local.get $p) (i32.const 2300))))
    (local.get $len))

  ;; is the text of a < the text of b (byte order)?
  (func $lex_less (param $a i32) (param $b i32) (result i32)
    (local $la i32) (local $lb i32) (local $i i32) (local $ca i32) (local $cb i32)
    (local.set $la (call $itoa (local.get $a) (i32.const 2048)))
    (local.set $lb (call $itoa (local.get $b) (i32.const 2112)))
    (block $done
      (loop $next
        (br_if $done (i32.or (i32.ge_u (local.get $i) (local.get $la)) (i32.ge_u (local.get $i) (local.get $lb))))
        (local.set $ca (i32.load8_u (i32.add (i32.const 2048) (local.get $i))))
        (local.set $cb (i32.load8_u (i32.add (i32.const 2112) (local.get $i))))
        (if (i32.ne (local.get $ca) (local.get $cb))
          (then (return (i32.lt_u (local.get $ca) (local.get $cb)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.lt_u (local.get $la) (local.get $lb)))

  (func $pad3 (param $v i32) (local $n i32) (local $x i32)
    ;; right-align v in width 3
    (local.set $n (call $itoa (local.get $v) (i32.const 2048)))
    (local.set $x (local.get $n))
    (loop $sp
      (if (i32.lt_u (local.get $x) (i32.const 3))
        (then (call $putc (i32.const 32))
              (local.set $x (i32.add (local.get $x) (i32.const 1)))
              (br $sp))))
    (call $put_int (local.get $v)))

  (func $lex_order (param $n i32) (result i32)
    ;; fills 1024.. with first..last sorted lexicographically; returns count
    (local $first i32) (local $last i32) (local $cnt i32) (local $i i32) (local $j i32) (local $key i32)
    (local.set $first (i32.const 1))
    (local.set $last (local.get $n))
    (if (i32.lt_s (local.get $n) (i32.const 1))
      (then (local.set $first (local.get $n)) (local.set $last (i32.const 1))))
    (local.set $i (local.get $first))
    (loop $gen
      (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $cnt) (i32.const 2))) (local.get $i))
      (local.set $cnt (i32.add (local.get $cnt) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $gen (i32.le_s (local.get $i) (local.get $last))))
    ;; insertion sort
    (local.set $i (i32.const 1))
    (block $sdone
      (loop $outer
        (br_if $sdone (i32.ge_u (local.get $i) (local.get $cnt)))
        (local.set $key (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $j (local.get $i))
        (block $idone
          (loop $inner
            (br_if $idone (i32.eqz (local.get $j)))
            (br_if $idone (i32.eqz (call $lex_less (local.get $key)
              (i32.load (i32.add (i32.const 1024) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))))))
            (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $j) (i32.const 2)))
              (i32.load (i32.add (i32.const 1024) (i32.shl (i32.sub (local.get $j) (i32.const 1)) (i32.const 2)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $inner)))
        (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $j) (i32.const 2))) (local.get $key))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $outer)))
    (local.get $cnt))

  (func (export "_start") (local $t i32) (local $n i32) (local $cnt i32) (local $k i32)
    (call $put_str (i32.const 3000) (i32.const 27))
    (loop $tests
      (local.set $n (i32.load (i32.add (i32.const 3100) (i32.shl (local.get $t) (i32.const 2)))))
      (local.set $cnt (call $lex_order (local.get $n)))
      (call $pad3 (local.get $n))
      (call $putc (i32.const 58)) (call $putc (i32.const 32)) (call $putc (i32.const 91))
      (local.set $k (i32.const 0))
      (loop $pr
        (if (i32.gt_u (local.get $k) (i32.const 0))
          (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
        (call $put_int (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $k) (i32.const 2)))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br_if $pr (i32.lt_u (local.get $k) (local.get $cnt))))
      (call $putc (i32.const 93)) (call $putc (i32.const 10))
      (local.set $t (i32.add (local.get $t) (i32.const 1)))
      (br_if $tests (i32.lt_u (local.get $t) (i32.const 5))))
    (call $flush)))
