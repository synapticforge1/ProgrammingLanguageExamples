;; Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. The eligible divisors are collected as low divisors (ascending)
;; and their cofactors (descending), which is already sorted order.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   eligible divisors (i32)  1536.. cofactors (i32)  1792.. partial sums (i32)
  ;;   2048..   text segments            4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  ;; 2048: header (125 bytes)
  (data (i32.const 2048)
    "Calmo numbers under 1,000:\0a"
    "Number  Eligible divisors           Partial sums\0a"
    "------------------------------------------------\0a")
  ;; 2200: "     [" (6)   2210: "]  \t[" (5)   2220: "]\n" (2)   2230: ", " (2)
  (data (i32.const 2200) "     [")
  (data (i32.const 2210) "]  \09[")
  (data (i32.const 2220) "]\0a")
  (data (i32.const 2230) ", ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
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

  ;; ---- i32 arrays ----
  (func $get (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $set (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $put_list (param $base i32) (param $count i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $count)))
        (if (i32.gt_u (local.get $i) (i32.const 0))
          (then (call $put_str (i32.const 2230) (i32.const 2))))
        (call $put_int (call $get (local.get $base) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; ---- the algorithm ----
  (func $is_prime (param $n i32) (result i32) (local $d i32)
    (if (i32.lt_u (local.get $n) (i32.const 2)) (then (return (i32.const 0))))
    (if (i32.eqz (i32.rem_u (local.get $n) (i32.const 2)))
      (then (return (i32.eq (local.get $n) (i32.const 2)))))
    (if (i32.eqz (i32.rem_u (local.get $n) (i32.const 3)))
      (then (return (i32.eq (local.get $n) (i32.const 3)))))
    (local.set $d (i32.const 5))
    (block $done
      (loop $next
        (br_if $done (i32.gt_u (i32.mul (local.get $d) (local.get $d)) (local.get $n)))
        (if (i32.eqz (i32.rem_u (local.get $n) (local.get $d))) (then (return (i32.const 0))))
        (local.set $d (i32.add (local.get $d) (i32.const 2)))
        (if (i32.eqz (i32.rem_u (local.get $n) (local.get $d))) (then (return (i32.const 0))))
        (local.set $d (i32.add (local.get $d) (i32.const 4)))
        (br $next)))
    (i32.const 1))

  ;; fills the array at 1024 with the eligible divisors of n, returns how many
  (func $eligible (param $n i32) (result i32)
    (local $k i32) (local $i i32) (local $nl i32) (local $nh i32) (local $j i32) (local $a i32)
    (local.set $k (i32.add (i32.const 1) (i32.and (local.get $n) (i32.const 1))))
    (local.set $i (i32.add (local.get $k) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.gt_u (i32.mul (local.get $i) (local.get $i)) (local.get $n)))
        (if (i32.eqz (i32.rem_u (local.get $n) (local.get $i)))
          (then
            (call $set (i32.const 1024) (local.get $nl) (local.get $i))
            (local.set $nl (i32.add (local.get $nl) (i32.const 1)))
            (local.set $j (i32.div_u (local.get $n) (local.get $i)))
            (if (i32.ne (local.get $j) (local.get $i))
              (then
                (call $set (i32.const 1536) (local.get $nh) (local.get $j))
                (local.set $nh (i32.add (local.get $nh) (i32.const 1)))))))
        (local.set $i (i32.add (local.get $i) (local.get $k)))
        (br $next)))
    (block $done2
      (loop $copy
        (br_if $done2 (i32.ge_u (local.get $a) (local.get $nh)))
        (call $set (i32.const 1024) (i32.add (local.get $nl) (local.get $a))
          (call $get (i32.const 1536)
            (i32.sub (i32.sub (local.get $nh) (i32.const 1)) (local.get $a))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (br $copy)))
    (i32.add (local.get $nl) (local.get $nh)))

  (func $run (local $i i32) (local $edc i32) (local $j i32) (local $psc i32) (local $ok i32) (local $sum i32)
    (call $put_str (i32.const 2048) (i32.const 125))
    (local.set $i (i32.const 2))
    (block $end
      (loop $number
        (br_if $end (i32.ge_u (local.get $i) (i32.const 1000)))
        (local.set $edc (call $eligible (local.get $i)))
        (if (i32.and (i32.ne (local.get $edc) (i32.const 0))
                     (i32.eqz (i32.rem_u (local.get $edc) (i32.const 3))))
          (then
            (local.set $ok (i32.const 1))
            (local.set $psc (i32.const 0))
            (local.set $j (i32.const 0))
            (block $stop
              (loop $group
                (br_if $stop (i32.ge_u (local.get $j) (local.get $edc)))
                (local.set $sum
                  (i32.add
                    (i32.add (call $get (i32.const 1024) (local.get $j))
                             (call $get (i32.const 1024) (i32.add (local.get $j) (i32.const 1))))
                    (call $get (i32.const 1024) (i32.add (local.get $j) (i32.const 2)))))
                (if (i32.eqz (call $is_prime (local.get $sum)))
                  (then
                    (local.set $ok (i32.const 0))
                    (br $stop)))
                (call $set (i32.const 1792) (local.get $psc) (local.get $sum))
                (local.set $psc (i32.add (local.get $psc) (i32.const 1)))
                (local.set $j (i32.add (local.get $j) (i32.const 3)))
                (br $group)))
            (if (local.get $ok)
              (then
                (if (i32.lt_u (local.get $i) (i32.const 100)) (then (call $putc (i32.const 32))))
                (if (i32.lt_u (local.get $i) (i32.const 10)) (then (call $putc (i32.const 32))))
                (call $put_int (local.get $i))
                (call $put_str (i32.const 2200) (i32.const 6))
                (call $put_list (i32.const 1024) (local.get $edc))
                (call $put_str (i32.const 2210) (i32.const 5))
                (call $put_list (i32.const 1792) (local.get $psc))
                (call $put_str (i32.const 2220) (i32.const 2))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $number))))

  (func (export "_start")
    (call $run)
    (call $flush)))
