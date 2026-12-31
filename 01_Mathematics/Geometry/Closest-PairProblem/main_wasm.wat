;; Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Grid algorithm of the Rosetta Code Go solution; the dict is an
;; open-addressing table in linear memory (65536 slots: i64 keys, i32 values; 0 means empty). The points come from the
;; shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647; a coordinate is
;; (state mod 100000000) / 1e6, x then y). Fixed decimals are printed from the value times 1e6 or 1e10 as an integer.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 32)
  ;; Memory layout:
  ;;   0..7 iovec, 8..11 bytes written, 16..63 scratch for int->text, 4096.. output buffer
  ;;   8192..8239 result pair (two 24-byte points)
  ;;   65536 S (20000 points of 24 bytes: x f64, y f64, key i64)   545536 S2 (the filtered copy)
  ;;   1048576 KEYS (65536 x i64)   1572864 VALS (65536 x i32)   1835008 NEXT (20000 x i32)
  (global $out (mut i32) (i32.const 4096))
  (global $S i32 (i32.const 65536))
  (global $S2 i32 (i32.const 545536))
  (global $KEYS i32 (i32.const 1048576))
  (global $VALS i32 (i32.const 1572864))
  (global $NEXT i32 (i32.const 1835008))
  (global $R i32 (i32.const 8192))
  (global $state (mut i64) (i64.const 1))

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

  (func $put_int (param $v i64) (local $p i32)
    (local.set $p (i32.const 60))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 60)))))

  ;; v * scale rounded to an integer, printed with $digits decimals (scale = 10^digits)
  (func $put_fixed (param $v f64) (param $digits i32)
    (local $unit i64) (local $k i64) (local $i i32) (local $div i64) (local $frac i64)
    (local.set $unit (i64.const 1))
    (loop $pow
      (local.set $unit (i64.mul (local.get $unit) (i64.const 10)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pow (i32.lt_u (local.get $i) (local.get $digits))))
    (local.set $k (i64.trunc_f64_s
      (f64.nearest (f64.mul (local.get $v) (f64.convert_i64_s (local.get $unit))))))
    (call $put_int (i64.div_u (local.get $k) (local.get $unit)))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $k) (local.get $unit)))
    (local.set $div (i64.div_u (local.get $unit) (i64.const 10)))
    (loop $dig
      (call $putc (i32.add (i32.const 48)
        (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $frac) (local.get $div)) (i64.const 10)))))
      (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
      (br_if $dig (i64.ne (local.get $div) (i64.const 0)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- generator ----
  (func $coord (result f64)
    (global.set $state
      (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (f64.div
      (f64.convert_i64_s (i64.rem_u (global.get $state) (i64.const 100000000)))
      (f64.const 1e6)))

  ;; ---- points and table ----
  (func $dist (param $a i32) (param $b i32) (result f64)
    (local $dx f64) (local $dy f64)
    (local.set $dx (f64.sub (f64.load (local.get $b)) (f64.load (local.get $a))))
    (local.set $dy (f64.sub (f64.load offset=8 (local.get $b)) (f64.load offset=8 (local.get $a))))
    (f64.sqrt (f64.add (f64.mul (local.get $dx) (local.get $dx)) (f64.mul (local.get $dy) (local.get $dy)))))

  (func $copy_pt (param $dst i32) (param $src i32)
    (f64.store (local.get $dst) (f64.load (local.get $src)))
    (f64.store offset=8 (local.get $dst) (f64.load offset=8 (local.get $src)))
    (i64.store offset=16 (local.get $dst) (i64.load offset=16 (local.get $src))))

  (func $clear_table (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 65536)))
        (i32.store (i32.add (global.get $VALS) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; the slot of a key: its own, or the first empty one on its probe path
  (func $slot (param $key i64) (result i32) (local $h i32)
    (local.set $h (i32.and
      (i32.wrap_i64 (i64.shr_u (i64.mul (local.get $key) (i64.const 0x9E3779B97F4A7C15)) (i64.const 32)))
      (i32.const 65535)))
    (block $done
      (loop $probe
        (br_if $done (i32.eqz (i32.load (i32.add (global.get $VALS) (i32.shl (local.get $h) (i32.const 2))))))
        (br_if $done (i64.eq (i64.load (i32.add (global.get $KEYS) (i32.shl (local.get $h) (i32.const 3)))) (local.get $key)))
        (local.set $h (i32.and (i32.add (local.get $h) (i32.const 1)) (i32.const 65535)))
        (br $probe)))
    (local.get $h))

  ;; stored value of a key (0 when absent)
  (func $tget (param $key i64) (result i32)
    (i32.load (i32.add (global.get $VALS) (i32.shl (call $slot (local.get $key)) (i32.const 2)))))

  (func $tset (param $key i64) (param $val i32) (local $h i32)
    (local.set $h (call $slot (local.get $key)))
    (i64.store (i32.add (global.get $KEYS) (i32.shl (local.get $h) (i32.const 3))) (local.get $key))
    (i32.store (i32.add (global.get $VALS) (i32.shl (local.get $h) (i32.const 2))) (local.get $val)))

  ;; the cell key of point address $a
  (func $cell (param $a i32) (param $inv_b f64) (param $mx i64) (result i64)
    (i64.add
      (i64.mul (i64.trunc_f64_s (f64.mul (f64.load (local.get $a)) (local.get $inv_b))) (local.get $mx))
      (i64.trunc_f64_s (f64.mul (f64.load offset=8 (local.get $a)) (local.get $inv_b)))))

  ;; offset k (0..8) of the 3x3 block: (k/3 - 1) * mx + (k%3 - 1)
  (func $ofs (param $k i32) (param $mx i64) (result i64)
    (i64.add
      (i64.mul (i64.sub (i64.extend_i32_u (i32.div_u (local.get $k) (i32.const 3))) (i64.const 1)) (local.get $mx))
      (i64.sub (i64.extend_i32_u (i32.rem_u (local.get $k) (i32.const 3))) (i64.const 1))))

  ;; ---- the algorithm: $n points in S; the pair goes to R; returns 1 when found ----
  (func $closest_pair (param $n i32) (result i32)
    (local $j i64) (local $rp i32) (local $dxi f64) (local $p i32) (local $dq f64) (local $inv_b f64)
    (local $mx i64) (local $i i32) (local $n2 i32) (local $nn i32) (local $k i32) (local $key i64)
    (local $mn f64) (local $found i32) (local $iq i32) (local $d1 f64) (local $a i32)
    (local.set $j (i64.const 1))
    (block $filtered
      (loop $filter
        (local.set $rp (i32.wrap_i64 (i64.rem_u (local.get $j) (i64.extend_i32_u (local.get $n)))))
        (local.set $dxi (f64.const 200))
        (local.set $p (i32.const 0))
        (block $d1
          (loop $d1l
            (br_if $d1 (i32.ge_u (local.get $p) (local.get $n)))
            (if (i32.ne (local.get $p) (local.get $rp))
              (then
                (local.set $dq (call $dist
                  (i32.add (global.get $S) (i32.mul (local.get $rp) (i32.const 24)))
                  (i32.add (global.get $S) (i32.mul (local.get $p) (i32.const 24)))))
                (if (f64.lt (local.get $dq) (local.get $dxi))
                  (then (local.set $dxi (local.get $dq))))))
            (local.set $p (i32.add (local.get $p) (i32.const 1)))
            (br $d1l)))
        (local.set $inv_b (f64.div (f64.const 3) (local.get $dxi)))
        (local.set $mx (i64.add (i64.trunc_f64_s (f64.mul (f64.const 100) (local.get $inv_b))) (i64.const 1)))
        (call $clear_table)
        (local.set $i (i32.const 0))
        (block $h1
          (loop $h1l
            (br_if $h1 (i32.ge_u (local.get $i) (local.get $n)))
            (local.set $a (i32.add (global.get $S) (i32.mul (local.get $i) (i32.const 24))))
            (local.set $key (call $cell (local.get $a) (local.get $inv_b) (local.get $mx)))
            (i64.store offset=16 (local.get $a) (local.get $key))
            (call $tset (local.get $key) (i32.add (call $tget (local.get $key)) (i32.const 1)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $h1l)))
        (local.set $n2 (i32.const 0))
        (local.set $i (i32.const 0))
        (block $f1
          (loop $f1l
            (br_if $f1 (i32.ge_u (local.get $i) (local.get $n)))
            (local.set $a (i32.add (global.get $S) (i32.mul (local.get $i) (i32.const 24))))
            (local.set $nn (i32.const 0))
            (local.set $k (i32.const 0))
            (block $nb
              (loop $nbl
                (br_if $nb (i32.ge_u (local.get $k) (i32.const 9)))
                (local.set $nn (i32.add (local.get $nn)
                  (call $tget (i64.add (i64.load offset=16 (local.get $a)) (call $ofs (local.get $k) (local.get $mx))))))
                (if (i32.gt_u (local.get $nn) (i32.const 1))
                  (then
                    (call $copy_pt (i32.add (global.get $S2) (i32.mul (local.get $n2) (i32.const 24))) (local.get $a))
                    (local.set $n2 (i32.add (local.get $n2) (i32.const 1)))
                    (br $nb)))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $nbl)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $f1l)))
        (br_if $filtered (i32.eqz (local.get $n2)))
        (local.set $i (i32.const 0))
        (block $cp
          (loop $cpl
            (br_if $cp (i32.ge_u (local.get $i) (local.get $n2)))
            (call $copy_pt
              (i32.add (global.get $S) (i32.mul (local.get $i) (i32.const 24)))
              (i32.add (global.get $S2) (i32.mul (local.get $i) (i32.const 24))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $cpl)))
        (local.set $n (local.get $n2))
        (local.set $j (i64.add (local.get $j) (i64.const 1)))
        (br $filter)))
    ;; final step: cells of size dxi, chains through NEXT in ascending index order
    (local.set $inv_b (f64.div (f64.const 1) (local.get $dxi)))
    (local.set $mx (i64.add (i64.trunc_f64_s (f64.mul (f64.const 100) (local.get $inv_b))) (i64.const 1)))
    (call $clear_table)
    (local.set $i (local.get $n))
    (block $c4
      (loop $c4l
        (br_if $c4 (i32.eqz (local.get $i)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (local.set $a (i32.add (global.get $S) (i32.mul (local.get $i) (i32.const 24))))
        (local.set $key (call $cell (local.get $a) (local.get $inv_b) (local.get $mx)))
        (i64.store offset=16 (local.get $a) (local.get $key))
        (i32.store (i32.add (global.get $NEXT) (i32.shl (local.get $i) (i32.const 2)))
          (i32.sub (call $tget (local.get $key)) (i32.const 1)))
        (call $tset (local.get $key) (i32.add (local.get $i) (i32.const 1)))
        (br $c4l)))
    (local.set $mn (f64.const 200))
    (local.set $i (i32.const 0))
    (block $s4
      (loop $s4l
        (br_if $s4 (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $a (i32.add (global.get $S) (i32.mul (local.get $i) (i32.const 24))))
        (local.set $k (i32.const 0))
        (block $ks
          (loop $ksl
            (br_if $ks (i32.ge_u (local.get $k) (i32.const 9)))
            (local.set $iq (i32.sub
              (call $tget (i64.add (i64.load offset=16 (local.get $a)) (call $ofs (local.get $k) (local.get $mx))))
              (i32.const 1)))
            (block $chain
              (loop $chl
                (br_if $chain (i32.lt_s (local.get $iq) (i32.const 0)))
                (if (i32.ne (local.get $i) (local.get $iq))
                  (then
                    (local.set $d1 (call $dist (local.get $a)
                      (i32.add (global.get $S) (i32.mul (local.get $iq) (i32.const 24)))))
                    (if (f64.lt (local.get $d1) (local.get $mn))
                      (then
                        (local.set $mn (local.get $d1))
                        (call $copy_pt (global.get $R) (local.get $a))
                        (call $copy_pt (i32.add (global.get $R) (i32.const 24))
                          (i32.add (global.get $S) (i32.mul (local.get $iq) (i32.const 24))))
                        (local.set $found (i32.const 1))))))
                (local.set $iq (i32.load (i32.add (global.get $NEXT) (i32.shl (local.get $iq) (i32.const 2)))))
                (br $chl)))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $ksl)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $s4l)))
    (local.get $found))

  (data (i32.const 3072) "Point 1: {X: ")
  (data (i32.const 3100) ", Y: ")
  (data (i32.const 3110) "}\0aPoint 2: {X: ")
  (data (i32.const 3130) "}\0aDistance: ")

  (func $main (export "_start") (local $i i32) (local $a i32) (local $x f64) (local $y f64)
    (block $gen
      (loop $genl
        (br_if $gen (i32.ge_u (local.get $i) (i32.const 20000)))
        (local.set $x (call $coord))
        (local.set $y (call $coord))
        (local.set $a (i32.add (global.get $S) (i32.mul (local.get $i) (i32.const 24))))
        (f64.store (local.get $a) (local.get $x))
        (f64.store offset=8 (local.get $a) (local.get $y))
        (i64.store offset=16 (local.get $a) (i64.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $genl)))
    (if (call $closest_pair (i32.const 20000))
      (then
        (call $put_str (i32.const 3072) (i32.const 13))
        (call $put_fixed (f64.load (global.get $R)) (i32.const 6))
        (call $put_str (i32.const 3100) (i32.const 5))
        (call $put_fixed (f64.load offset=8 (global.get $R)) (i32.const 6))
        (call $put_str (i32.const 3110) (i32.const 15))
        (call $put_fixed (f64.load offset=24 (global.get $R)) (i32.const 6))
        (call $put_str (i32.const 3100) (i32.const 5))
        (call $put_fixed (f64.load offset=32 (global.get $R)) (i32.const 6))
        (call $put_str (i32.const 3130) (i32.const 12))
        (call $put_fixed (call $dist (global.get $R) (i32.add (global.get $R) (i32.const 24))) (i32.const 10))
        (call $putc (i32.const 10))))
    (call $flush))
)
