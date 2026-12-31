;; Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. The bank uses decimal arithmetic rounded to 500 digits, half even,
;; as Python's decimal context does (see main_py.py). A big integer is a slot in memory: an i32 length, then one byte
;; per decimal digit, least significant first.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 4)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128..144  the 17 fraction digits of div16
  ;;   1024..   e (527 characters)      2048.. strings    2200.. the 10 sequence indexes
  ;;   4096..   output buffer (flushed once at the end)
  ;;   8192..   big-integer slots of 1208 bytes: 0..100 the sequence M(n), 101 T, 102 U, 103 R, 104 P, 105 POS,
  ;;            106 NEG, 107 AV, 108 DEN, 109 ONE, 110 B (the bank balance)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351")
  (data (i32.const 2048) "Bank balance after 25 years =  ")      ;; 31 bytes
  (data (i32.const 2100) " -> ")                                 ;; 4 bytes
  (data (i32.const 2110) "rump(77617, 33096) =  ")               ;; 22 bytes
  (data (i32.const 2200) "\03\04\05\06\07\08\14\1e\32\64")       ;; 3 4 5 6 7 8 20 30 50 100

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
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

  ;; ---- big integers ----
  (func $slot (param $i i32) (result i32)
    (i32.add (i32.const 8192) (i32.mul (local.get $i) (i32.const 1208))))
  (func $len (param $a i32) (result i32) (i32.load (local.get $a)))
  (func $setlen (param $a i32) (param $n i32) (i32.store (local.get $a) (local.get $n)))
  (func $dig (param $a i32) (param $i i32) (result i32)
    (i32.load8_u (i32.add (i32.add (local.get $a) (i32.const 4)) (local.get $i))))
  (func $setdig (param $a i32) (param $i i32) (param $v i32)
    (i32.store8 (i32.add (i32.add (local.get $a) (i32.const 4)) (local.get $i)) (local.get $v)))

  (func $big_of (param $a i32) (param $v i32)
    (call $setlen (local.get $a) (i32.const 0))
    (block $done
      (loop $l
        (br_if $done (i32.le_s (local.get $v) (i32.const 0)))
        (call $setdig (local.get $a) (call $len (local.get $a)) (i32.rem_u (local.get $v) (i32.const 10)))
        (call $setlen (local.get $a) (i32.add (call $len (local.get $a)) (i32.const 1)))
        (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
        (br $l))))

  (func $big_copy (param $dst i32) (param $src i32) (local $i i32)
    (call $setlen (local.get $dst) (call $len (local.get $src)))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (call $len (local.get $src))))
        (call $setdig (local.get $dst) (local.get $i) (call $dig (local.get $src) (local.get $i)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l))))

  (func $big_trim (param $a i32)
    (block $done
      (loop $l
        (br_if $done (i32.eqz (call $len (local.get $a))))
        (br_if $done (i32.ne (call $dig (local.get $a) (i32.sub (call $len (local.get $a)) (i32.const 1))) (i32.const 0)))
        (call $setlen (local.get $a) (i32.sub (call $len (local.get $a)) (i32.const 1)))
        (br $l))))

  (func $big_pow10 (param $a i32) (param $s i32) (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $s)))
        (call $setdig (local.get $a) (local.get $i) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (call $setdig (local.get $a) (local.get $s) (i32.const 1))
    (call $setlen (local.get $a) (i32.add (local.get $s) (i32.const 1))))

  (func $big_mul_small (param $a i32) (param $k i32)
    (local $i i32) (local $carry i32) (local $v i32) (local $n i32)
    (local.set $n (call $len (local.get $a)))
    (block $d1
      (loop $l1
        (br_if $d1 (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $v (i32.add
          (i32.mul (call $dig (local.get $a) (local.get $i)) (local.get $k))
          (local.get $carry)))
        (call $setdig (local.get $a) (local.get $i) (i32.rem_u (local.get $v) (i32.const 10)))
        (local.set $carry (i32.div_u (local.get $v) (i32.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.eqz (local.get $carry)))
        (call $setdig (local.get $a) (local.get $n) (i32.rem_u (local.get $carry) (i32.const 10)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (local.set $carry (i32.div_u (local.get $carry) (i32.const 10)))
        (br $l2)))
    (call $setlen (local.get $a) (local.get $n)))

  (func $big_cmp (param $a i32) (param $b i32) (result i32)
    (local $i i32) (local $x i32) (local $y i32)
    (if (i32.ne (call $len (local.get $a)) (call $len (local.get $b)))
      (then
        (return (select (i32.const -1) (i32.const 1)
          (i32.lt_u (call $len (local.get $a)) (call $len (local.get $b)))))))
    (local.set $i (call $len (local.get $a)))
    (block $done
      (loop $l
        (br_if $done (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (local.set $x (call $dig (local.get $a) (local.get $i)))
        (local.set $y (call $dig (local.get $b) (local.get $i)))
        (if (i32.ne (local.get $x) (local.get $y))
          (then (return (select (i32.const -1) (i32.const 1) (i32.lt_u (local.get $x) (local.get $y))))))
        (br $l)))
    (i32.const 0))

  ;; a += b
  (func $big_add (param $a i32) (param $b i32)
    (local $i i32) (local $n i32) (local $la i32) (local $lb i32) (local $carry i32) (local $v i32)
    (local.set $la (call $len (local.get $a)))
    (local.set $lb (call $len (local.get $b)))
    (local.set $n (select (local.get $la) (local.get $lb) (i32.gt_u (local.get $la) (local.get $lb))))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $v (i32.add (i32.add
          (select (call $dig (local.get $a) (local.get $i)) (i32.const 0) (i32.lt_u (local.get $i) (local.get $la)))
          (select (call $dig (local.get $b) (local.get $i)) (i32.const 0) (i32.lt_u (local.get $i) (local.get $lb))))
          (local.get $carry)))
        (call $setdig (local.get $a) (local.get $i) (i32.rem_u (local.get $v) (i32.const 10)))
        (local.set $carry (i32.div_u (local.get $v) (i32.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (if (local.get $carry)
      (then
        (call $setdig (local.get $a) (local.get $n) (local.get $carry))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))))
    (call $setlen (local.get $a) (local.get $n)))

  ;; a -= b, requires a >= b
  (func $big_sub (param $a i32) (param $b i32)
    (local $i i32) (local $la i32) (local $lb i32) (local $borrow i32) (local $v i32)
    (local.set $la (call $len (local.get $a)))
    (local.set $lb (call $len (local.get $b)))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $i) (local.get $la)))
        (local.set $v (i32.sub (i32.sub
          (call $dig (local.get $a) (local.get $i))
          (select (call $dig (local.get $b) (local.get $i)) (i32.const 0) (i32.lt_u (local.get $i) (local.get $lb))))
          (local.get $borrow)))
        (local.set $borrow (i32.lt_s (local.get $v) (i32.const 0)))
        (call $setdig (local.get $a) (local.get $i)
          (select (i32.add (local.get $v) (i32.const 10)) (local.get $v) (local.get $borrow)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (call $big_trim (local.get $a)))

  ;; drops the k lowest digits
  (func $big_shr (param $a i32) (param $k i32) (local $i i32) (local $n i32)
    (local.set $n (call $len (local.get $a)))
    (if (i32.ge_u (local.get $k) (local.get $n))
      (then (call $setlen (local.get $a) (i32.const 0)))
      (else
        (block $done
          (loop $l
            (br_if $done (i32.ge_u (local.get $i) (i32.sub (local.get $n) (local.get $k))))
            (call $setdig (local.get $a) (local.get $i)
              (call $dig (local.get $a) (i32.add (local.get $i) (local.get $k))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l)))
        (call $setlen (local.get $a) (i32.sub (local.get $n) (local.get $k))))))

  ;; num / den with 16 decimals, half up (num, den > 0), written to the output
  (func $div16_put (param $num i32) (param $den i32)
    (local $r i32) (local $q0 i32) (local $i i32) (local $dg i32)
    (local.set $r (call $slot (i32.const 103)))
    (call $big_copy (local.get $r) (local.get $num))
    (block $d0
      (loop $l0
        (br_if $d0 (i32.lt_s (call $big_cmp (local.get $r) (local.get $den)) (i32.const 0)))
        (call $big_sub (local.get $r) (local.get $den))
        (local.set $q0 (i32.add (local.get $q0) (i32.const 1)))
        (br $l0)))
    (local.set $i (i32.const 0))
    (block $d1
      (loop $l1
        (br_if $d1 (i32.ge_u (local.get $i) (i32.const 17)))
        (call $big_mul_small (local.get $r) (i32.const 10))
        (local.set $dg (i32.const 0))
        (block $d2
          (loop $l2
            (br_if $d2 (i32.lt_s (call $big_cmp (local.get $r) (local.get $den)) (i32.const 0)))
            (call $big_sub (local.get $r) (local.get $den))
            (local.set $dg (i32.add (local.get $dg) (i32.const 1)))
            (br $l2)))
        (i32.store8 (i32.add (i32.const 128) (local.get $i)) (local.get $dg))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    (if (i32.ge_u (i32.load8_u (i32.const 144)) (i32.const 5))
      (then
        (local.set $i (i32.const 15))
        (block $d3
          (loop $l3
            (br_if $d3 (i32.lt_s (local.get $i) (i32.const 0)))
            (br_if $d3 (i32.ne (i32.load8_u (i32.add (i32.const 128) (local.get $i))) (i32.const 9)))
            (i32.store8 (i32.add (i32.const 128) (local.get $i)) (i32.const 0))
            (local.set $i (i32.sub (local.get $i) (i32.const 1)))
            (br $l3)))
        (if (i32.ge_s (local.get $i) (i32.const 0))
          (then
            (i32.store8 (i32.add (i32.const 128) (local.get $i))
              (i32.add (i32.load8_u (i32.add (i32.const 128) (local.get $i))) (i32.const 1))))
          (else (local.set $q0 (i32.add (local.get $q0) (i32.const 1)))))))
    (call $put_int (local.get $q0))
    (call $putc (i32.const 46))
    (local.set $i (i32.const 0))
    (block $d4
      (loop $l4
        (br_if $d4 (i32.ge_u (local.get $i) (i32.const 16)))
        (call $putc (i32.add (i32.const 48) (i32.load8_u (i32.add (i32.const 128) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l4))))

  ;; ---- the three tasks ----
  ;; v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
  ;; (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
  (func $pathological_series
    (local $k i32) (local $t i32) (local $u i32) (local $nx i32) (local $i i32) (local $n i32)
    (local.set $t (call $slot (i32.const 101)))
    (local.set $u (call $slot (i32.const 102)))
    (call $big_of (call $slot (i32.const 2)) (i32.const 8))
    (call $big_of (call $slot (i32.const 3)) (i32.const 148))
    (call $big_of (call $slot (i32.const 4)) (i32.const 1388))
    (local.set $k (i32.const 4))
    (block $done
      (loop $l
        (br_if $done (i32.ge_u (local.get $k) (i32.const 100)))
        (call $big_copy (local.get $t) (call $slot (i32.sub (local.get $k) (i32.const 2))))
        (call $big_mul_small (local.get $t) (i32.const 3000))
        (local.set $nx (call $slot (i32.add (local.get $k) (i32.const 1))))
        (call $big_copy (local.get $nx) (call $slot (local.get $k)))
        (call $big_mul_small (local.get $nx) (i32.const 111))
        (call $big_add (local.get $nx) (local.get $t))
        (call $big_copy (local.get $u) (call $slot (i32.sub (local.get $k) (i32.const 1))))
        (call $big_mul_small (local.get $u) (i32.const 1130))
        (call $big_sub (local.get $nx) (local.get $u))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $l)))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.ge_u (local.get $i) (i32.const 10)))
        (local.set $n (i32.load8_u (i32.add (i32.const 2200) (local.get $i))))
        ;; the index right-aligned in 4 columns
        (if (i32.lt_u (local.get $n) (i32.const 1000)) (then (call $putc (i32.const 32))))
        (if (i32.lt_u (local.get $n) (i32.const 100)) (then (call $putc (i32.const 32))))
        (if (i32.lt_u (local.get $n) (i32.const 10)) (then (call $putc (i32.const 32))))
        (call $put_int (local.get $n))
        (call $put_str (i32.const 2100) (i32.const 4))
        (call $div16_put (call $slot (local.get $n)) (call $slot (i32.sub (local.get $n) (i32.const 1))))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
    (call $putc (i32.const 10)))

  ;; value = m / 10^s, rounded to 500 significant digits, half to even; returns the new s
  (func $round500 (param $a i32) (param $s i32) (result i32)
    (local $len i32) (local $k i32) (local $c i32) (local $i i32) (local $top i32)
    (local.set $len (call $len (local.get $a)))
    (if (i32.le_u (local.get $len) (i32.const 500)) (then (return (local.get $s))))
    (local.set $k (i32.sub (local.get $len) (i32.const 500)))
    (local.set $top (call $dig (local.get $a) (i32.sub (local.get $k) (i32.const 1))))
    (if (i32.ne (local.get $top) (i32.const 5))
      (then
        (local.set $c (select (i32.const 1) (i32.const -1) (i32.gt_u (local.get $top) (i32.const 5)))))
      (else
        (block $d
          (loop $l
            (br_if $d (i32.ge_u (local.get $i) (i32.sub (local.get $k) (i32.const 1))))
            (if (i32.ne (call $dig (local.get $a) (local.get $i)) (i32.const 0))
              (then (local.set $c (i32.const 1))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l)))))
    (call $big_shr (local.get $a) (local.get $k))
    (local.set $s (i32.sub (local.get $s) (local.get $k)))
    (if (i32.or
          (i32.gt_s (local.get $c) (i32.const 0))
          (i32.and (i32.eqz (local.get $c)) (i32.and (call $dig (local.get $a) (i32.const 0)) (i32.const 1))))
      (then
        (call $big_add (local.get $a) (call $slot (i32.const 109)))
        (if (i32.gt_u (call $len (local.get $a)) (i32.const 500))
          (then
            (call $big_shr (local.get $a) (i32.const 1))
            (local.set $s (i32.sub (local.get $s) (i32.const 1)))))))
    (local.get $s))

  ;; the balance m / 10^s with 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
  (func $put_fixed16 (param $m i32) (param $s i32) (param $neg i32)
    (local $t i32) (local $round_up i32) (local $len i32) (local $total i32) (local $i i32)
    (local.set $t (call $slot (i32.const 101)))
    (local.set $round_up (i32.and
      (i32.lt_u (i32.sub (local.get $s) (i32.const 17)) (call $len (local.get $m)))
      (i32.ge_u (call $dig (local.get $m) (i32.sub (local.get $s) (i32.const 17))) (i32.const 5))))
    (call $big_copy (local.get $t) (local.get $m))
    (call $big_shr (local.get $t) (i32.sub (local.get $s) (i32.const 16)))
    (if (local.get $round_up) (then (call $big_add (local.get $t) (call $slot (i32.const 109)))))
    (local.set $len (call $len (local.get $t)))
    (if (i32.and (local.get $neg) (i32.gt_u (local.get $len) (i32.const 0)))
      (then (call $putc (i32.const 45))))
    (local.set $total (select (local.get $len) (i32.const 17) (i32.gt_u (local.get $len) (i32.const 17))))
    (local.set $i (local.get $total))
    (block $done
      (loop $l
        (br_if $done (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (call $putc (i32.add (i32.const 48)
          (select (call $dig (local.get $t) (local.get $i)) (i32.const 0) (i32.lt_u (local.get $i) (local.get $len)))))
        (if (i32.eq (local.get $i) (i32.const 16)) (then (call $putc (i32.const 46))))
        (br $l))))

  ;; the bank runs once to year 255 and prints years 25 and 200 to 255 on the way
  ;; (each year's balance is the same as a separate run to that year)
  (func $chaotic_bank_society
    (local $b i32) (local $p i32) (local $n i32) (local $j i32) (local $pos i32) (local $c i32)
    (local $s i32) (local $neg i32) (local $year i32)
    (local.set $b (call $slot (i32.const 110)))
    (local.set $p (call $slot (i32.const 104)))
    ;; count the digits of e, then store them most significant last
    (local.set $pos (i32.const 0))
    (block $d1
      (loop $l1
        (br_if $d1 (i32.ge_u (local.get $pos) (i32.const 527)))
        (if (i32.ne (i32.load8_u (i32.add (i32.const 1024) (local.get $pos))) (i32.const 46))
          (then (local.set $n (i32.add (local.get $n) (i32.const 1)))))
        (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
        (br $l1)))
    (local.set $pos (i32.const 0))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.ge_u (local.get $pos) (i32.const 527)))
        (local.set $c (i32.load8_u (i32.add (i32.const 1024) (local.get $pos))))
        (if (i32.ne (local.get $c) (i32.const 46))
          (then
            (call $setdig (local.get $b)
              (i32.sub (i32.sub (local.get $n) (i32.const 1)) (local.get $j))
              (i32.sub (local.get $c) (i32.const 48)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))))
        (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
        (br $l2)))
    (call $setlen (local.get $b) (local.get $n))
    (call $big_trim (local.get $b))
    (local.set $s (i32.sub (local.get $n) (i32.const 1)))
    (call $big_pow10 (local.get $p) (local.get $s))
    (call $big_sub (local.get $b) (local.get $p))
    (local.set $s (call $round500 (local.get $b) (local.get $s)))
    (local.set $year (i32.const 1))
    (block $d3
      (loop $l3
        (br_if $d3 (i32.gt_u (local.get $year) (i32.const 255)))
        (call $big_mul_small (local.get $b) (local.get $year))
        (local.set $s (call $round500 (local.get $b) (local.get $s)))
        (call $big_pow10 (local.get $p) (local.get $s))
        (if (i32.eqz (local.get $neg))
          (then
            (if (i32.ge_s (call $big_cmp (local.get $b) (local.get $p)) (i32.const 0))
              (then (call $big_sub (local.get $b) (local.get $p)))
              (else
                (call $big_sub (local.get $p) (local.get $b))
                (call $big_copy (local.get $b) (local.get $p))
                (local.set $neg (i32.const 1)))))
          (else (call $big_add (local.get $b) (local.get $p))))
        (local.set $s (call $round500 (local.get $b) (local.get $s)))
        (if (i32.eq (local.get $year) (i32.const 25))
          (then
            (call $put_str (i32.const 2048) (i32.const 31))
            (call $put_fixed16 (local.get $b) (local.get $s) (local.get $neg))
            (call $putc (i32.const 10))
            (call $putc (i32.const 10))))
        (if (i32.and
              (i32.ge_u (local.get $year) (i32.const 200))
              (i32.eqz (i32.rem_u (local.get $year) (i32.const 5))))
          (then
            (call $put_int (local.get $year))
            (call $put_str (i32.const 2100) (i32.const 4))
            (call $put_fixed16 (local.get $b) (local.get $s) (local.get $neg))
            (call $putc (i32.const 10))))
        (local.set $year (i32.add (local.get $year) (i32.const 1)))
        (br $l3)))
    (call $putc (i32.const 10)))

  ;; 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
  ;; pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
  (func $siegfried_rump
    (local $pos i32) (local $t i32) (local $neg i32) (local $av i32) (local $den i32) (local $i i32)
    (local.set $pos (call $slot (i32.const 105)))
    (local.set $t (call $slot (i32.const 101)))
    (local.set $neg (call $slot (i32.const 106)))
    (local.set $av (call $slot (i32.const 107)))
    (local.set $den (call $slot (i32.const 108)))
    (call $big_of (local.get $pos) (i32.mul (i32.const 1335) (i32.const 8274)))
    (local.set $i (i32.const 0))
    (loop $a (call $big_mul_small (local.get $pos) (i32.const 33096))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $a (i32.lt_u (local.get $i) (i32.const 5))))
    (call $big_of (local.get $t) (i32.mul (i32.const 11) (i32.const 16548)))
    (local.set $i (i32.const 0))
    (loop $b (call $big_mul_small (local.get $t) (i32.const 33096))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $b (i32.lt_u (local.get $i) (i32.const 7))))
    (call $big_add (local.get $pos) (local.get $t))
    (call $big_of (local.get $t) (i32.const 11))
    (local.set $i (i32.const 0))
    (loop $c (call $big_mul_small (local.get $t) (i32.const 77617))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $c (i32.lt_u (local.get $i) (i32.const 4))))
    (call $big_mul_small (local.get $t) (i32.const 33096))
    (call $big_mul_small (local.get $t) (i32.const 33096))
    (call $big_add (local.get $pos) (local.get $t))
    (call $big_of (local.get $neg) (i32.const 1)) ;; b^6
    (local.set $i (i32.const 0))
    (loop $d (call $big_mul_small (local.get $neg) (i32.const 33096))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $d (i32.lt_u (local.get $i) (i32.const 6))))
    (call $big_of (local.get $t) (i32.const 121))
    (local.set $i (i32.const 0))
    (loop $e (call $big_mul_small (local.get $t) (i32.const 33096))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $e (i32.lt_u (local.get $i) (i32.const 4))))
    (call $big_add (local.get $neg) (local.get $t))
    (call $big_of (local.get $t) (i32.const 2))
    (call $big_add (local.get $neg) (local.get $t))
    (call $big_mul_small (local.get $neg) (i32.const 77617))
    (call $big_mul_small (local.get $neg) (i32.const 77617))
    ;; r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    (call $big_sub (local.get $neg) (local.get $pos))
    (call $big_mul_small (local.get $neg) (i32.const 66192))
    (call $big_of (local.get $av) (i32.const 77617))
    (call $big_of (local.get $den) (i32.const 66192))
    (call $put_str (i32.const 2110) (i32.const 22))
    (if (i32.ge_s (call $big_cmp (local.get $neg) (local.get $av)) (i32.const 0))
      (then
        (call $putc (i32.const 45))
        (call $big_sub (local.get $neg) (local.get $av))
        (call $div16_put (local.get $neg) (local.get $den)))
      (else
        (call $big_sub (local.get $av) (local.get $neg))
        (call $div16_put (local.get $av) (local.get $den))))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $big_of (call $slot (i32.const 109)) (i32.const 1))
    (call $pathological_series)
    (call $chaotic_bank_society)
    (call $siegfried_rump)
    (call $flush)))
