;; Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The mesh is a list of points (x, y, z, f64) and a list of quad faces (four i32 indexes each) in linear memory, as in the Python and Go solutions.
;; Output: the printer handles |x| < 2 (14 decimals, trailing zeros dropped, an exact tie to the even digit, ".0" on a whole number), D74.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 2)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write, 8..11 bytes written, 64.. zero-terminated strings, 4096.. output buffer (flushed once)
  ;;   65536.. mesh A points (f64 x 3 per point), 69632 mesh A faces (i32 x 4), 73728 / 77824 mesh B points / faces,
  ;;   81920 face points, 86016 edge keys, 88064 / 89088 edge low / high point, 90112 edge centers, 96256 edge points,
  ;;   102400 / 105472 sums of face points / edge centers per point, 108544 / 109056 counts of faces / edges per point
  (data (i32.const 64) "Catmull-Clark subdivision of a cube, 2 iterations\0a\00")
  (data (i32.const 128) "iteration \00")
  (data (i32.const 144) " points, \00")
  (data (i32.const 160) " faces\0a\00")
  (data (i32.const 176) "points\0a\00")
  (data (i32.const 192) "faces\0a\00")
  (global $out (mut i32) (i32.const 4096))
  (global $rnp (mut i32) (i32.const 0))
  (global $PA i32 (i32.const 65536))
  (global $FA i32 (i32.const 69632))
  (global $PB i32 (i32.const 73728))
  (global $FB i32 (i32.const 77824))
  (global $FP i32 (i32.const 81920))
  (global $KEYS i32 (i32.const 86016))
  (global $ELO i32 (i32.const 88064))
  (global $EHI i32 (i32.const 89088))
  (global $EC i32 (i32.const 90112))
  (global $EP i32 (i32.const 96256))
  (global $TF i32 (i32.const 102400))
  (global $TE i32 (i32.const 105472))
  (global $CF i32 (i32.const 108544))
  (global $CE i32 (i32.const 109056))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $putz (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; non-negative integer in decimal
  (func $put_int (param $n i32)
    (local $d i32) (local $started i32)
    (local.set $d (i32.const 1000000000))
    (block $done
      (loop $next
        (if (i32.or (local.get $started) (i32.ge_u (local.get $n) (local.get $d)))
          (then
            (local.set $started (i32.const 1))
            (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $n) (local.get $d))))
            (local.set $n (i32.rem_u (local.get $n) (local.get $d)))))
        (br_if $done (i32.eq (local.get $d) (i32.const 1)))
        (local.set $d (i32.div_u (local.get $d) (i32.const 10)))
        (br $next)))
    (if (i32.eqz (local.get $started)) (then (call $putc (i32.const 48)))))

  ;; x rounded to 14 decimals, an exact tie going to the even digit, as "d.ddd" without trailing zeros, at least "d.0"
  (func $put_f64 (param $x f64)
    (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $len i32) (local $start i32) (local $i i32) (local $frac i64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (local.set $v (f64.mul (local.get $x) (f64.const 1e14)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $q) (i64.const 100000000000000)))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (i64.const 100000000000000)))
    (local.set $len (i32.const 14))
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                   (i64.eqz (i64.rem_u (local.get $frac) (i64.const 10))))
        (then
          (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
      (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; ---- memory accessors ----
  ;; f64 element j of triple i (base + (3i + j) * 8)
  (func $p3 (param $b i32) (param $i i32) (param $j i32) (result f64)
    (f64.load (i32.add (local.get $b) (i32.shl (i32.add (i32.mul (i32.const 3) (local.get $i)) (local.get $j)) (i32.const 3)))))
  (func $p3s (param $b i32) (param $i i32) (param $j i32) (param $v f64)
    (f64.store (i32.add (local.get $b) (i32.shl (i32.add (i32.mul (i32.const 3) (local.get $i)) (local.get $j)) (i32.const 3))) (local.get $v)))
  ;; i32 element k of quad i (base + (4i + k) * 4)
  (func $q4 (param $b i32) (param $i i32) (param $k i32) (result i32)
    (i32.load (i32.add (local.get $b) (i32.shl (i32.add (i32.mul (i32.const 4) (local.get $i)) (local.get $k)) (i32.const 2)))))
  (func $q4s (param $b i32) (param $i i32) (param $k i32) (param $v i32)
    (i32.store (i32.add (local.get $b) (i32.shl (i32.add (i32.mul (i32.const 4) (local.get $i)) (local.get $k)) (i32.const 2))) (local.get $v)))
  ;; i32 element i
  (func $ia (param $b i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $b) (i32.shl (local.get $i) (i32.const 2)))))
  (func $ias (param $b i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $b) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))
  (func $imin (param $a i32) (param $b i32) (result i32)
    (select (local.get $a) (local.get $b) (i32.lt_s (local.get $a) (local.get $b))))
  (func $imax (param $a i32) (param $b i32) (result i32)
    (select (local.get $b) (local.get $a) (i32.lt_s (local.get $a) (local.get $b))))

  ;; ---- one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad ----
  ;; reads points $sp and faces $sf (np points, nf faces), writes points $dp and faces $df, sets $rnp to the new point count
  (func $subdivide (param $sp i32) (param $sf i32) (param $np i32) (param $nf i32) (param $dp i32) (param $df i32)
    (local $f i32) (local $j i32) (local $k i32) (local $v i32) (local $e i32) (local $i i32) (local $nk i32) (local $ne i32)
    (local $lo i32) (local $hi i32) (local $f1 i32) (local $f2 i32) (local $a i32) (local $b i32) (local $x i32) (local $y i32)
    (local $key i32) (local $w i32) (local $found i32)
    (local $s f64) (local $t f64) (local $cfp f64) (local $u f64) (local $n f64) (local $m1 f64) (local $m2 f64) (local $m3 f64)
    (local $afp f64) (local $ame f64) (local $p1 f64) (local $p2 f64) (local $p3 f64) (local $p4 f64)
    (local $q0 i32) (local $q1 i32) (local $q2 i32) (local $q3 i32) (local $e0 i32) (local $e1 i32) (local $e2 i32) (local $e3 i32)

    ;; face point: average of the face's points
    (local.set $f (i32.const 0))
    (block $fe (loop $fl
      (br_if $fe (i32.ge_s (local.get $f) (local.get $nf)))
      (local.set $j (i32.const 0))
      (block $je (loop $jl
        (br_if $je (i32.ge_s (local.get $j) (i32.const 3)))
        (local.set $s (f64.const 0))
        (local.set $k (i32.const 0))
        (block $ke (loop $kl
          (br_if $ke (i32.ge_s (local.get $k) (i32.const 4)))
          (local.set $s (f64.add (local.get $s)
            (call $p3 (local.get $sp) (call $q4 (local.get $sf) (local.get $f) (local.get $k)) (local.get $j))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $kl)))
        (call $p3s (global.get $FP) (local.get $f) (local.get $j) (f64.div (local.get $s) (f64.const 4)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $jl)))
      (local.set $f (i32.add (local.get $f) (i32.const 1)))
      (br $fl)))

    ;; edges as sorted keys (low point, high point, face)
    (local.set $nk (i32.const 0))
    (local.set $f (i32.const 0))
    (block $fe2 (loop $fl2
      (br_if $fe2 (i32.ge_s (local.get $f) (local.get $nf)))
      (local.set $k (i32.const 0))
      (block $ke2 (loop $kl2
        (br_if $ke2 (i32.ge_s (local.get $k) (i32.const 4)))
        (local.set $a (call $q4 (local.get $sf) (local.get $f) (local.get $k)))
        (local.set $b (call $q4 (local.get $sf) (local.get $f) (i32.and (i32.add (local.get $k) (i32.const 1)) (i32.const 3))))
        (call $ias (global.get $KEYS) (local.get $nk)
          (i32.add
            (i32.mul
              (i32.add (i32.mul (call $imin (local.get $a) (local.get $b)) (i32.const 1000)) (call $imax (local.get $a) (local.get $b)))
              (i32.const 1000))
            (local.get $f)))
        (local.set $nk (i32.add (local.get $nk) (i32.const 1)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $kl2)))
      (local.set $f (i32.add (local.get $f) (i32.const 1)))
      (br $fl2)))
    ;; insertion sort of the keys
    (local.set $x (i32.const 1))
    (block $xe (loop $xl
      (br_if $xe (i32.ge_s (local.get $x) (local.get $nk)))
      (local.set $key (call $ia (global.get $KEYS) (local.get $x)))
      (local.set $y (i32.sub (local.get $x) (i32.const 1)))
      (block $ye (loop $yl
        (br_if $ye (i32.lt_s (local.get $y) (i32.const 0)))
        (br_if $ye (i32.le_s (call $ia (global.get $KEYS) (local.get $y)) (local.get $key)))
        (call $ias (global.get $KEYS) (i32.add (local.get $y) (i32.const 1)) (call $ia (global.get $KEYS) (local.get $y)))
        (local.set $y (i32.sub (local.get $y) (i32.const 1)))
        (br $yl)))
      (call $ias (global.get $KEYS) (i32.add (local.get $y) (i32.const 1)) (local.get $key))
      (local.set $x (i32.add (local.get $x) (i32.const 1)))
      (br $xl)))

    ;; merge an edge shared by two faces; edge center and edge point
    (local.set $i (i32.const 0))
    (local.set $ne (i32.const 0))
    (block $ie (loop $il
      (br_if $ie (i32.ge_s (local.get $i) (local.get $nk)))
      (local.set $key (call $ia (global.get $KEYS) (local.get $i)))
      (local.set $lo (i32.div_s (local.get $key) (i32.const 1000000)))
      (local.set $hi (i32.rem_s (i32.div_s (local.get $key) (i32.const 1000)) (i32.const 1000)))
      (local.set $f1 (i32.rem_s (local.get $key) (i32.const 1000)))
      (local.set $f2 (local.get $f1))
      (local.set $found (i32.const 0))
      (if (i32.lt_s (i32.add (local.get $i) (i32.const 1)) (local.get $nk))
        (then
          (if (i32.eq (i32.div_s (call $ia (global.get $KEYS) (i32.add (local.get $i) (i32.const 1))) (i32.const 1000))
                      (i32.div_s (local.get $key) (i32.const 1000)))
            (then (local.set $found (i32.const 1))))))
      (if (local.get $found)
        (then
          (local.set $f2 (i32.rem_s (call $ia (global.get $KEYS) (i32.add (local.get $i) (i32.const 1))) (i32.const 1000)))
          (local.set $i (i32.add (local.get $i) (i32.const 2))))
        (else
          (local.set $i (i32.add (local.get $i) (i32.const 1)))))
      (call $ias (global.get $ELO) (local.get $ne) (local.get $lo))
      (call $ias (global.get $EHI) (local.get $ne) (local.get $hi))
      (local.set $j (i32.const 0))
      (block $je2 (loop $jl2
        (br_if $je2 (i32.ge_s (local.get $j) (i32.const 3)))
        (local.set $s (f64.add (call $p3 (local.get $sp) (local.get $lo) (local.get $j)) (call $p3 (local.get $sp) (local.get $hi) (local.get $j))))
        (call $p3s (global.get $EC) (local.get $ne) (local.get $j) (f64.div (local.get $s) (f64.const 2)))
        (local.set $t (f64.add (call $p3 (global.get $FP) (local.get $f1) (local.get $j)) (call $p3 (global.get $FP) (local.get $f2) (local.get $j))))
        (local.set $cfp (f64.div (local.get $t) (f64.const 2)))
        (local.set $u (f64.add (call $p3 (global.get $EC) (local.get $ne) (local.get $j)) (local.get $cfp)))
        (call $p3s (global.get $EP) (local.get $ne) (local.get $j) (f64.div (local.get $u) (f64.const 2)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $jl2)))
      (local.set $ne (i32.add (local.get $ne) (i32.const 1)))
      (br $il)))

    ;; clear the sums and the counts
    (local.set $v (i32.const 0))
    (block $ve (loop $vl
      (br_if $ve (i32.ge_s (local.get $v) (local.get $np)))
      (call $p3s (global.get $TF) (local.get $v) (i32.const 0) (f64.const 0))
      (call $p3s (global.get $TF) (local.get $v) (i32.const 1) (f64.const 0))
      (call $p3s (global.get $TF) (local.get $v) (i32.const 2) (f64.const 0))
      (call $p3s (global.get $TE) (local.get $v) (i32.const 0) (f64.const 0))
      (call $p3s (global.get $TE) (local.get $v) (i32.const 1) (f64.const 0))
      (call $p3s (global.get $TE) (local.get $v) (i32.const 2) (f64.const 0))
      (call $ias (global.get $CF) (local.get $v) (i32.const 0))
      (call $ias (global.get $CE) (local.get $v) (i32.const 0))
      (local.set $v (i32.add (local.get $v) (i32.const 1)))
      (br $vl)))

    ;; sums of the face points around each point
    (local.set $f (i32.const 0))
    (block $fe3 (loop $fl3
      (br_if $fe3 (i32.ge_s (local.get $f) (local.get $nf)))
      (local.set $k (i32.const 0))
      (block $ke3 (loop $kl3
        (br_if $ke3 (i32.ge_s (local.get $k) (i32.const 4)))
        (local.set $v (call $q4 (local.get $sf) (local.get $f) (local.get $k)))
        (local.set $j (i32.const 0))
        (block $je3 (loop $jl3
          (br_if $je3 (i32.ge_s (local.get $j) (i32.const 3)))
          (call $p3s (global.get $TF) (local.get $v) (local.get $j)
            (f64.add (call $p3 (global.get $TF) (local.get $v) (local.get $j)) (call $p3 (global.get $FP) (local.get $f) (local.get $j))))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br $jl3)))
        (call $ias (global.get $CF) (local.get $v) (i32.add (call $ia (global.get $CF) (local.get $v)) (i32.const 1)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $kl3)))
      (local.set $f (i32.add (local.get $f) (i32.const 1)))
      (br $fl3)))

    ;; sums of the edge centers around each point
    (local.set $e (i32.const 0))
    (block $ee (loop $el
      (br_if $ee (i32.ge_s (local.get $e) (local.get $ne)))
      (local.set $w (i32.const 0))
      (block $we (loop $wl
        (br_if $we (i32.ge_s (local.get $w) (i32.const 2)))
        (local.set $v (select (call $ia (global.get $ELO) (local.get $e)) (call $ia (global.get $EHI) (local.get $e)) (i32.eqz (local.get $w))))
        (local.set $j (i32.const 0))
        (block $je4 (loop $jl4
          (br_if $je4 (i32.ge_s (local.get $j) (i32.const 3)))
          (call $p3s (global.get $TE) (local.get $v) (local.get $j)
            (f64.add (call $p3 (global.get $TE) (local.get $v) (local.get $j)) (call $p3 (global.get $EC) (local.get $e) (local.get $j))))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br $jl4)))
        (call $ias (global.get $CE) (local.get $v) (i32.add (call $ia (global.get $CE) (local.get $v)) (i32.const 1)))
        (local.set $w (i32.add (local.get $w) (i32.const 1)))
        (br $wl)))
      (local.set $e (i32.add (local.get $e) (i32.const 1)))
      (br $el)))

    ;; new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    (local.set $v (i32.const 0))
    (block $ve2 (loop $vl2
      (br_if $ve2 (i32.ge_s (local.get $v) (local.get $np)))
      (local.set $n (f64.convert_i32_s (call $ia (global.get $CF) (local.get $v))))
      (local.set $m1 (f64.div (f64.sub (local.get $n) (f64.const 3)) (local.get $n)))
      (local.set $m2 (f64.div (f64.const 1) (local.get $n)))
      (local.set $m3 (f64.div (f64.const 2) (local.get $n)))
      (local.set $j (i32.const 0))
      (block $je5 (loop $jl5
        (br_if $je5 (i32.ge_s (local.get $j) (i32.const 3)))
        (local.set $afp (f64.div (call $p3 (global.get $TF) (local.get $v) (local.get $j)) (local.get $n)))
        (local.set $ame (f64.div (call $p3 (global.get $TE) (local.get $v) (local.get $j)) (f64.convert_i32_s (call $ia (global.get $CE) (local.get $v)))))
        (local.set $p1 (f64.mul (call $p3 (local.get $sp) (local.get $v) (local.get $j)) (local.get $m1)))
        (local.set $p2 (f64.mul (local.get $afp) (local.get $m2)))
        (local.set $p3 (f64.mul (local.get $ame) (local.get $m3)))
        (local.set $p4 (f64.add (local.get $p1) (local.get $p2)))
        (call $p3s (local.get $dp) (local.get $v) (local.get $j) (f64.add (local.get $p4) (local.get $p3)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $jl5)))
      (local.set $v (i32.add (local.get $v) (i32.const 1)))
      (br $vl2)))
    ;; then the face points and the edge points
    (local.set $f (i32.const 0))
    (block $fe4 (loop $fl4
      (br_if $fe4 (i32.ge_s (local.get $f) (local.get $nf)))
      (local.set $j (i32.const 0))
      (block $je6 (loop $jl6
        (br_if $je6 (i32.ge_s (local.get $j) (i32.const 3)))
        (call $p3s (local.get $dp) (i32.add (local.get $np) (local.get $f)) (local.get $j) (call $p3 (global.get $FP) (local.get $f) (local.get $j)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $jl6)))
      (local.set $f (i32.add (local.get $f) (i32.const 1)))
      (br $fl4)))
    (local.set $e (i32.const 0))
    (block $ee2 (loop $el2
      (br_if $ee2 (i32.ge_s (local.get $e) (local.get $ne)))
      (local.set $j (i32.const 0))
      (block $je7 (loop $jl7
        (br_if $je7 (i32.ge_s (local.get $j) (i32.const 3)))
        (call $p3s (local.get $dp) (i32.add (i32.add (local.get $np) (local.get $nf)) (local.get $e)) (local.get $j)
          (call $p3 (global.get $EP) (local.get $e) (local.get $j)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $jl7)))
      (local.set $e (i32.add (local.get $e) (i32.const 1)))
      (br $el2)))
    (global.set $rnp (i32.add (i32.add (local.get $np) (local.get $nf)) (local.get $ne)))

    ;; each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    (local.set $f (i32.const 0))
    (block $fe5 (loop $fl5
      (br_if $fe5 (i32.ge_s (local.get $f) (local.get $nf)))
      (local.set $k (i32.const 0))
      (block $ke5 (loop $kl5
        (br_if $ke5 (i32.ge_s (local.get $k) (i32.const 4)))
        (local.set $a (call $q4 (local.get $sf) (local.get $f) (local.get $k)))
        (local.set $b (call $q4 (local.get $sf) (local.get $f) (i32.and (i32.add (local.get $k) (i32.const 1)) (i32.const 3))))
        (local.set $lo (call $imin (local.get $a) (local.get $b)))
        (local.set $hi (call $imax (local.get $a) (local.get $b)))
        (local.set $e (i32.const 0))
        (block $ee3 (loop $el3
          (br_if $ee3 (i32.ge_s (local.get $e) (local.get $ne)))
          (if (i32.and (i32.eq (call $ia (global.get $ELO) (local.get $e)) (local.get $lo))
                       (i32.eq (call $ia (global.get $EHI) (local.get $e)) (local.get $hi)))
            (then
              (local.set $x (i32.add (i32.add (local.get $np) (local.get $nf)) (local.get $e)))
              (br $ee3)))
          (local.set $e (i32.add (local.get $e) (i32.const 1)))
          (br $el3)))
        ;; keep this quad's corner a and edge point ab in slot k
        (if (i32.eq (local.get $k) (i32.const 0)) (then (local.set $q0 (local.get $a)) (local.set $e0 (local.get $x))))
        (if (i32.eq (local.get $k) (i32.const 1)) (then (local.set $q1 (local.get $a)) (local.set $e1 (local.get $x))))
        (if (i32.eq (local.get $k) (i32.const 2)) (then (local.set $q2 (local.get $a)) (local.set $e2 (local.get $x))))
        (if (i32.eq (local.get $k) (i32.const 3)) (then (local.set $q3 (local.get $a)) (local.set $e3 (local.get $x))))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $kl5)))
      (local.set $y (i32.add (local.get $np) (local.get $f)))
      (local.set $x (i32.mul (i32.const 4) (local.get $f)))
      ;; new quad 4f + k = (corner k, edge k, face point, edge k - 1)
      (call $q4s (local.get $df) (local.get $x) (i32.const 0) (local.get $q0))
      (call $q4s (local.get $df) (local.get $x) (i32.const 1) (local.get $e0))
      (call $q4s (local.get $df) (local.get $x) (i32.const 2) (local.get $y))
      (call $q4s (local.get $df) (local.get $x) (i32.const 3) (local.get $e3))
      (local.set $x (i32.add (local.get $x) (i32.const 1)))
      (call $q4s (local.get $df) (local.get $x) (i32.const 0) (local.get $q1))
      (call $q4s (local.get $df) (local.get $x) (i32.const 1) (local.get $e1))
      (call $q4s (local.get $df) (local.get $x) (i32.const 2) (local.get $y))
      (call $q4s (local.get $df) (local.get $x) (i32.const 3) (local.get $e0))
      (local.set $x (i32.add (local.get $x) (i32.const 1)))
      (call $q4s (local.get $df) (local.get $x) (i32.const 0) (local.get $q2))
      (call $q4s (local.get $df) (local.get $x) (i32.const 1) (local.get $e2))
      (call $q4s (local.get $df) (local.get $x) (i32.const 2) (local.get $y))
      (call $q4s (local.get $df) (local.get $x) (i32.const 3) (local.get $e1))
      (local.set $x (i32.add (local.get $x) (i32.const 1)))
      (call $q4s (local.get $df) (local.get $x) (i32.const 0) (local.get $q3))
      (call $q4s (local.get $df) (local.get $x) (i32.const 1) (local.get $e3))
      (call $q4s (local.get $df) (local.get $x) (i32.const 2) (local.get $y))
      (call $q4s (local.get $df) (local.get $x) (i32.const 3) (local.get $e2))
      (local.set $f (i32.add (local.get $f) (i32.const 1)))
      (br $fl5))))

  ;; "iteration N: P points, F faces"
  (func $report (param $it i32) (param $np i32) (param $nf i32)
    (call $putz (i32.const 128))
    (call $put_int (local.get $it))
    (call $putc (i32.const 58))
    (call $putc (i32.const 32))
    (call $put_int (local.get $np))
    (call $putz (i32.const 144))
    (call $put_int (local.get $nf))
    (call $putz (i32.const 160)))

  (func (export "_start")
    (local $i i32) (local $np i32) (local $nf i32)
    ;; the cube: 8 points and 6 quads
    (call $p3s (global.get $PA) (i32.const 0) (i32.const 0) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 0) (i32.const 1) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 0) (i32.const 2) (f64.const 1))
    (call $p3s (global.get $PA) (i32.const 1) (i32.const 0) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 1) (i32.const 1) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 1) (i32.const 2) (f64.const 1))
    (call $p3s (global.get $PA) (i32.const 2) (i32.const 0) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 2) (i32.const 1) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 2) (i32.const 2) (f64.const 1))
    (call $p3s (global.get $PA) (i32.const 3) (i32.const 0) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 3) (i32.const 1) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 3) (i32.const 2) (f64.const 1))
    (call $p3s (global.get $PA) (i32.const 4) (i32.const 0) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 4) (i32.const 1) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 4) (i32.const 2) (f64.const -1))
    (call $p3s (global.get $PA) (i32.const 5) (i32.const 0) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 5) (i32.const 1) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 5) (i32.const 2) (f64.const -1))
    (call $p3s (global.get $PA) (i32.const 6) (i32.const 0) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 6) (i32.const 1) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 6) (i32.const 2) (f64.const -1))
    (call $p3s (global.get $PA) (i32.const 7) (i32.const 0) (f64.const -1)) (call $p3s (global.get $PA) (i32.const 7) (i32.const 1) (f64.const 1)) (call $p3s (global.get $PA) (i32.const 7) (i32.const 2) (f64.const -1))
    ;; faces {0,1,2,3} {3,2,4,5} {5,4,6,7} {7,0,3,5} {7,6,1,0} {6,1,2,4}
    (call $q4s (global.get $FA) (i32.const 0) (i32.const 0) (i32.const 0)) (call $q4s (global.get $FA) (i32.const 0) (i32.const 1) (i32.const 1)) (call $q4s (global.get $FA) (i32.const 0) (i32.const 2) (i32.const 2)) (call $q4s (global.get $FA) (i32.const 0) (i32.const 3) (i32.const 3))
    (call $q4s (global.get $FA) (i32.const 1) (i32.const 0) (i32.const 3)) (call $q4s (global.get $FA) (i32.const 1) (i32.const 1) (i32.const 2)) (call $q4s (global.get $FA) (i32.const 1) (i32.const 2) (i32.const 4)) (call $q4s (global.get $FA) (i32.const 1) (i32.const 3) (i32.const 5))
    (call $q4s (global.get $FA) (i32.const 2) (i32.const 0) (i32.const 5)) (call $q4s (global.get $FA) (i32.const 2) (i32.const 1) (i32.const 4)) (call $q4s (global.get $FA) (i32.const 2) (i32.const 2) (i32.const 6)) (call $q4s (global.get $FA) (i32.const 2) (i32.const 3) (i32.const 7))
    (call $q4s (global.get $FA) (i32.const 3) (i32.const 0) (i32.const 7)) (call $q4s (global.get $FA) (i32.const 3) (i32.const 1) (i32.const 0)) (call $q4s (global.get $FA) (i32.const 3) (i32.const 2) (i32.const 3)) (call $q4s (global.get $FA) (i32.const 3) (i32.const 3) (i32.const 5))
    (call $q4s (global.get $FA) (i32.const 4) (i32.const 0) (i32.const 7)) (call $q4s (global.get $FA) (i32.const 4) (i32.const 1) (i32.const 6)) (call $q4s (global.get $FA) (i32.const 4) (i32.const 2) (i32.const 1)) (call $q4s (global.get $FA) (i32.const 4) (i32.const 3) (i32.const 0))
    (call $q4s (global.get $FA) (i32.const 5) (i32.const 0) (i32.const 6)) (call $q4s (global.get $FA) (i32.const 5) (i32.const 1) (i32.const 1)) (call $q4s (global.get $FA) (i32.const 5) (i32.const 2) (i32.const 2)) (call $q4s (global.get $FA) (i32.const 5) (i32.const 3) (i32.const 4))

    (call $putz (i32.const 64))
    (call $subdivide (global.get $PA) (global.get $FA) (i32.const 8) (i32.const 6) (global.get $PB) (global.get $FB))
    (local.set $np (global.get $rnp))
    (local.set $nf (i32.const 24))
    (call $report (i32.const 1) (local.get $np) (local.get $nf))
    (call $subdivide (global.get $PB) (global.get $FB) (local.get $np) (local.get $nf) (global.get $PA) (global.get $FA))
    (local.set $np (global.get $rnp))
    (local.set $nf (i32.const 96))
    (call $report (i32.const 2) (local.get $np) (local.get $nf))

    (call $putz (i32.const 176))
    (local.set $i (i32.const 0))
    (block $pe (loop $pl
      (br_if $pe (i32.ge_s (local.get $i) (local.get $np)))
      (call $put_int (local.get $i))
      (call $putc (i32.const 32))
      (call $put_f64 (call $p3 (global.get $PA) (local.get $i) (i32.const 0)))
      (call $putc (i32.const 32))
      (call $put_f64 (call $p3 (global.get $PA) (local.get $i) (i32.const 1)))
      (call $putc (i32.const 32))
      (call $put_f64 (call $p3 (global.get $PA) (local.get $i) (i32.const 2)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $pl)))
    (call $putz (i32.const 192))
    (local.set $i (i32.const 0))
    (block $qe (loop $ql
      (br_if $qe (i32.ge_s (local.get $i) (local.get $nf)))
      (call $put_int (local.get $i))
      (call $putc (i32.const 32))
      (call $put_int (call $q4 (global.get $FA) (local.get $i) (i32.const 0)))
      (call $putc (i32.const 32))
      (call $put_int (call $q4 (global.get $FA) (local.get $i) (i32.const 1)))
      (call $putc (i32.const 32))
      (call $put_int (call $q4 (global.get $FA) (local.get $i) (i32.const 2)))
      (call $putc (i32.const 32))
      (call $put_int (call $q4 (global.get $FA) (local.get $i) (i32.const 3)))
      (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $ql)))
    (call $flush)))
