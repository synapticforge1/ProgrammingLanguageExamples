;; Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. The product is generated with an odometer of indices (no allocation).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   test cases as i32 words: n, then n x (len, values...); a final n = 0 ends the data
  ;;   2048..   odometer indices (i32 each)   2112..  address of each list's len word (i32 each)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; Cases: {1,2}x{3,4}; {3,4}x{1,2}; {1,2}x{}; {}x{1,2}; {1776,1789}x{7,12}x{4,14,23}x{0,1};
  ;;        {1,2,3}x{30}x{500,100}; {1,2,3}x{}x{500,100}
  (data (i32.const 1024) "\02\00\00\00" "\02\00\00\00" "\01\00\00\00" "\02\00\00\00" "\02\00\00\00" "\03\00\00\00" "\04\00\00\00" "\02\00\00\00" "\02\00\00\00" "\03\00\00\00" "\04\00\00\00" "\02\00\00\00" "\01\00\00\00" "\02\00\00\00" "\02\00\00\00" "\02\00\00\00" "\01\00\00\00" "\02\00\00\00" "\00\00\00\00" "\02\00\00\00" "\00\00\00\00" "\02\00\00\00" "\01\00\00\00" "\02\00\00\00" "\04\00\00\00" "\02\00\00\00" "\f0\06\00\00" "\fd\06\00\00" "\02\00\00\00" "\07\00\00\00" "\0c\00\00\00" "\03\00\00\00" "\04\00\00\00" "\0e\00\00\00" "\17\00\00\00" "\02\00\00\00" "\00\00\00\00" "\01\00\00\00" "\03\00\00\00" "\03\00\00\00" "\01\00\00\00" "\02\00\00\00" "\03\00\00\00" "\01\00\00\00" "\1e\00\00\00" "\02\00\00\00" "\f4\01\00\00" "\64\00\00\00" "\03\00\00\00" "\03\00\00\00" "\01\00\00\00" "\02\00\00\00" "\03\00\00\00" "\00\00\00\00" "\02\00\00\00" "\f4\01\00\00" "\64\00\00\00" "\00\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_sep (param $sep i32)
    ;; sep 0 = ", "   sep 1 = " x "
    (if (i32.eqz (local.get $sep))
      (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))
      (else (call $putc (i32.const 32)) (call $putc (i32.const 120)) (call $putc (i32.const 32)))))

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

  ;; print the list whose len word is at $p as [a, b, c]
  (func $print_list (param $p i32) (local $i i32) (local $len i32)
    (local.set $len (i32.load (local.get $p)))
    (call $putc (i32.const 91))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $put_sep (i32.const 0))))
        (call $put_int (i32.load (i32.add (local.get $p)
          (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 2)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 93)))

  ;; element $k of list $i at its current odometer position
  (func $elem (param $i i32) (result i32)
    (i32.load (i32.add
      (i32.load (i32.add (i32.const 2112) (i32.shl (local.get $i) (i32.const 2))))
      (i32.shl (i32.add (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2)))) (i32.const 1))
               (i32.const 2)))))

  (func $len (param $i i32) (result i32)
    (i32.load (i32.load (i32.add (i32.const 2112) (i32.shl (local.get $i) (i32.const 2))))))

  (func $_start (export "_start")
    (local $p i32) (local $n i32) (local $i i32) (local $j i32) (local $empty i32) (local $first i32) (local $more i32)
    (local.set $p (i32.const 1024))
    (block $all_done
      (loop $case
        (local.set $n (i32.load (local.get $p)))
        (br_if $all_done (i32.eqz (local.get $n)))
        (local.set $p (i32.add (local.get $p) (i32.const 4)))
        ;; left-hand side: the lists, joined by " x "
        (local.set $empty (i32.const 0))
        (local.set $i (i32.const 0))
        (loop $lists
          (i32.store (i32.add (i32.const 2112) (i32.shl (local.get $i) (i32.const 2))) (local.get $p))
          (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
          (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $put_sep (i32.const 1))))
          (call $print_list (local.get $p))
          (if (i32.eqz (i32.load (local.get $p))) (then (local.set $empty (i32.const 1))))
          (local.set $p (i32.add (local.get $p)
            (i32.shl (i32.add (i32.load (local.get $p)) (i32.const 1)) (i32.const 2))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br_if $lists (i32.lt_u (local.get $i) (local.get $n))))
        (call $putc (i32.const 10))
        (call $putc (i32.const 91))
        ;; the product, unless some list is empty
        (if (i32.eqz (local.get $empty))
          (then
            (local.set $first (i32.const 1))
            (local.set $more (i32.const 1))
            (loop $tuples
              (if (i32.eqz (local.get $first)) (then (call $put_sep (i32.const 0))))
              (local.set $first (i32.const 0))
              (call $putc (i32.const 91))
              (local.set $i (i32.const 0))
              (loop $elems
                (if (i32.gt_u (local.get $i) (i32.const 0)) (then (call $put_sep (i32.const 0))))
                (call $put_int (call $elem (local.get $i)))
                (local.set $i (i32.add (local.get $i) (i32.const 1)))
                (br_if $elems (i32.lt_u (local.get $i) (local.get $n))))
              (call $putc (i32.const 93))
              ;; advance the odometer, last list fastest
              (local.set $j (i32.sub (local.get $n) (i32.const 1)))
              (block $carry
                (loop $step
                  (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2)))
                    (i32.add (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2)))) (i32.const 1)))
                  (br_if $carry (i32.lt_u
                    (i32.load (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2))))
                    (call $len (local.get $j))))
                  (i32.store (i32.add (i32.const 2048) (i32.shl (local.get $j) (i32.const 2))) (i32.const 0))
                  (if (i32.eqz (local.get $j))
                    (then (local.set $more (i32.const 0)) (br $carry)))
                  (local.set $j (i32.sub (local.get $j) (i32.const 1)))
                  (br $step)))
              (br_if $tuples (local.get $more)))))
        (call $putc (i32.const 93))
        (call $putc (i32.const 10))
        (call $putc (i32.const 10))
        (br $case)))
    (call $flush))
)
