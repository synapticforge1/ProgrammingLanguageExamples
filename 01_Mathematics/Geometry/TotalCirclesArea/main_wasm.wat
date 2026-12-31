;; Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Float output follows D74: the bounding box and each area estimate print rounded to 14 significant digits ($fmt: scale by a
;; power of ten so 14 digits precede the point, round half to even, print the digits, drop trailing zeros, ".0" on a whole
;; number; it assumes 1 <= |x| < 1e14). The 4-decimal check value is the area times 10000 rounded to a whole number.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec, 8..11 bytes written     64..   constant strings
  ;;   2048.. scratch digits               4096.. output buffer (flushed once at the end)
  ;;   7000.. bounding box (4 x f64)       8192.. circles (x, y, r: 24 bytes each)    9216.. circles2 (x, y, r*r)
  (data (i32.const 64) "Originally ")
  (data (i32.const 80) " circles\n")
  (data (i32.const 96) "Bounding box: (")
  (data (i32.const 112) ", ")
  (data (i32.const 120) ")\n")
  (data (i32.const 128) "  down to ")
  (data (i32.const 144) "  due to some being wholly covered by others\n")
  (data (i32.const 208) "Points: ")
  (data (i32.const 224) ", Area estimate: ")
  (data (i32.const 256) "The value has settled to ")
  (global $out (mut i32) (i32.const 4096))
  (global $cptr (mut i32) (i32.const 8192))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; a non-negative integer, left-padded with spaces to $width characters
  (func $put_int (param $v i64) (param $width i32)
    (local $n i32) (local $i i32) (local $t i64)
    (local.set $t (local.get $v))
    ;; digits, least significant first, into 2100..
    (loop $dig
      (i32.store8 (i32.add (i32.const 2100) (local.get $n)) (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $t) (i64.const 10)))))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (local.set $t (i64.div_u (local.get $t) (i64.const 10)))
      (br_if $dig (i64.ne (local.get $t) (i64.const 0))))
    (local.set $i (local.get $n))
    (block $pd
      (loop $pad
        (br_if $pd (i32.ge_s (local.get $i) (local.get $width)))
        (call $putc (i32.const 32))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pad)))
    (loop $out
      (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (call $putc (i32.load8_u (i32.add (i32.const 2100) (local.get $n))))
      (br_if $out (i32.gt_s (local.get $n) (i32.const 0)))))

  ;; x rounded to 14 significant digits (D74), shortest form
  (func $fmt (param $x f64)
    (local $a f64) (local $s f64) (local $k i32) (local $v f64) (local $n f64) (local $d f64)
    (local $ni i64) (local $i i32) (local $fl i32) (local $ip i32)
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45))))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $s (f64.const 1))
    (block $b1
      (loop $l1
        (br_if $b1 (f64.ge (f64.mul (local.get $a) (local.get $s)) (f64.const 1e13)))
        (local.set $s (f64.mul (local.get $s) (f64.const 10)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $l1)))
    (block $b2
      (loop $l2
        (br_if $b2 (f64.lt (f64.mul (local.get $a) (local.get $s)) (f64.const 1e14)))
        (local.set $s (f64.div (local.get $s) (f64.const 10)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $l2)))
    (local.set $v (f64.mul (local.get $a) (local.get $s)))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    ;; round half to even
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and
            (f64.eq (local.get $d) (f64.const 0.5))
            (f64.ne (f64.mul (f64.floor (f64.mul (local.get $n) (f64.const 0.5))) (f64.const 2)) (local.get $n))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $ni (i64.trunc_f64_u (local.get $n)))
    ;; rounding up to 1e14 leaves 15 digits: 1 followed by zeros, one decimal fewer
    (if (i64.ge_u (local.get $ni) (i64.const 100000000000000))
      (then
        (local.set $ni (i64.div_u (local.get $ni) (i64.const 10)))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))))
    ;; the 14 digits, most significant first, into 2048..2061
    (local.set $i (i32.const 13))
    (loop $dg
      (i32.store8 (i32.add (i32.const 2048) (local.get $i)) (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $ni) (i64.const 10)))))
      (local.set $ni (i64.div_u (local.get $ni) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $dg (i32.ge_s (local.get $i) (i32.const 0))))
    ;; k decimals follow the 14 - k integer digits; drop trailing zeros
    (local.set $ip (i32.sub (i32.const 14) (local.get $k)))
    (local.set $fl (local.get $k))
    (block $tz
      (loop $tl
        (br_if $tz (i32.le_s (local.get $fl) (i32.const 0)))
        (br_if $tz (i32.ne (i32.load8_u (i32.add (i32.const 2047) (i32.add (local.get $ip) (local.get $fl)))) (i32.const 48)))
        (local.set $fl (i32.sub (local.get $fl) (i32.const 1)))
        (br $tl)))
    (call $puts (i32.const 2048) (local.get $ip))
    (call $putc (i32.const 46))
    (if (i32.eqz (local.get $fl))
      (then (call $putc (i32.const 48)))
      (else (call $puts (i32.add (i32.const 2048) (local.get $ip)) (local.get $fl)))))

  ;; the check value (area * 10000 rounded) with 4 decimals, as Python's "%.4f"
  (func $fixed4 (param $sc i64)
    (local $fp i32)
    (call $put_int (i64.div_u (local.get $sc) (i64.const 10000)) (i32.const 0))
    (call $putc (i32.const 46))
    (local.set $fp (i32.wrap_i64 (i64.rem_u (local.get $sc) (i64.const 10000))))
    (call $putc (i32.add (i32.const 48) (i32.div_u (local.get $fp) (i32.const 1000))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $fp) (i32.const 100)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $fp) (i32.const 10)) (i32.const 10))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $fp) (i32.const 10)))))

  ;; Van der Corput sequence, term n in the given base
  (func $vdc (param $n i64) (param $base i64) (result f64)
    (local $v f64) (local $denom f64) (local $t i64)
    (local.set $denom (f64.const 1))
    (local.set $t (local.get $n))
    (block $done
      (loop $lp
        (br_if $done (i64.eqz (local.get $t)))
        (local.set $denom (f64.mul (local.get $denom) (f64.convert_i64_s (local.get $base))))
        (local.set $v (f64.add (local.get $v)
          (f64.div (f64.convert_i64_s (i64.rem_u (local.get $t) (local.get $base))) (local.get $denom))))
        (local.set $t (i64.div_u (local.get $t) (local.get $base)))
        (br $lp)))
    (local.get $v))

  ;; appends a circle to the table at 8192
  (func $put (param $x f64) (param $y f64) (param $r f64)
    (f64.store (global.get $cptr) (local.get $x))
    (f64.store offset=8 (global.get $cptr) (local.get $y))
    (f64.store offset=16 (global.get $cptr) (local.get $r))
    (global.set $cptr (i32.add (global.get $cptr) (i32.const 24))))

  ;; min x, max x, min y, max y of the first $n circles into 7000..7031
  (func $bbox (param $n i32)
    (local $i i32) (local $p i32) (local $x f64) (local $y f64) (local $r f64) (local $t f64)
    (f64.store (i32.const 7000) (f64.const 1e300))
    (f64.store (i32.const 7008) (f64.const -1e300))
    (f64.store (i32.const 7016) (f64.const 1e300))
    (f64.store (i32.const 7024) (f64.const -1e300))
    (local.set $p (i32.const 8192))
    (block $done
      (loop $lp
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $x (f64.load (local.get $p)))
        (local.set $y (f64.load offset=8 (local.get $p)))
        (local.set $r (f64.load offset=16 (local.get $p)))
        (f64.store (i32.const 7000) (f64.min (f64.load (i32.const 7000)) (f64.sub (local.get $x) (local.get $r))))
        (f64.store (i32.const 7008) (f64.max (f64.load (i32.const 7008)) (f64.add (local.get $x) (local.get $r))))
        (f64.store (i32.const 7016) (f64.min (f64.load (i32.const 7016)) (f64.sub (local.get $y) (local.get $r))))
        (f64.store (i32.const 7024) (f64.max (f64.load (i32.const 7024)) (f64.add (local.get $y) (local.get $r))))
        (local.set $p (i32.add (local.get $p) (i32.const 24)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lp))))

  ;; is circle $j inside circle $i (both addresses in the table)?
  (func $inside (param $pi i32) (param $pj i32) (result i32)
    (local $dx f64) (local $dy f64) (local $dr f64)
    (local.set $dx (f64.sub (f64.load (local.get $pj)) (f64.load (local.get $pi))))
    (local.set $dy (f64.sub (f64.load offset=8 (local.get $pj)) (f64.load offset=8 (local.get $pi))))
    (local.set $dr (f64.sub (f64.load offset=16 (local.get $pi)) (f64.load offset=16 (local.get $pj))))
    (f64.le
      (f64.add (f64.mul (local.get $dx) (local.get $dx)) (f64.mul (local.get $dy) (local.get $dy)))
      (f64.mul (local.get $dr) (local.get $dr))))

  ;; removes the circles covered by an earlier (larger) one; returns the new count
  (func $remove_covered (param $n i32) (result i32)
    (local $i i32) (local $j i32) (local $k i32)
    (block $idone
      (loop $iloop
        (br_if $idone (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $j (i32.sub (local.get $n) (i32.const 1)))
        (block $jdone
          (loop $jloop
            (br_if $jdone (i32.le_s (local.get $j) (local.get $i)))
            (if (call $inside
                  (i32.add (i32.const 8192) (i32.mul (local.get $i) (i32.const 24)))
                  (i32.add (i32.const 8192) (i32.mul (local.get $j) (i32.const 24))))
              (then
                ;; shift the later circles down one place
                (local.set $k (local.get $j))
                (block $sdone
                  (loop $sloop
                    (br_if $sdone (i32.ge_s (i32.add (local.get $k) (i32.const 1)) (local.get $n)))
                    (memory.copy
                      (i32.add (i32.const 8192) (i32.mul (local.get $k) (i32.const 24)))
                      (i32.add (i32.const 8192) (i32.mul (i32.add (local.get $k) (i32.const 1)) (i32.const 24)))
                      (i32.const 24))
                    (local.set $k (i32.add (local.get $k) (i32.const 1)))
                    (br $sloop)))
                (local.set $n (i32.sub (local.get $n) (i32.const 1)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $jloop)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $iloop)))
    (local.get $n))

  (func $main (export "_start")
    (local $n i32) (local $i i32) (local $j i32) (local $kx f64) (local $ky f64) (local $kr f64)
    (local $minx f64) (local $maxx f64) (local $miny f64) (local $maxy f64) (local $scalex f64) (local $scaley f64)
    (local $p i32) (local $q i32) (local $pcount i64) (local $inside i64) (local $last i64) (local $sc i64)
    (local $px f64) (local $py f64) (local $dx f64) (local $dy f64) (local $area f64) (local $k i32)
    (call $put (f64.const 1.6417233788) (f64.const 1.6121789534) (f64.const 0.0848270516))
    (call $put (f64.const -1.4944608174) (f64.const 1.2077959613) (f64.const 1.1039549836))
    (call $put (f64.const 0.6110294452) (f64.const -0.6907087527) (f64.const 0.9089162485))
    (call $put (f64.const 0.3844862411) (f64.const 0.2923344616) (f64.const 0.2375743054))
    (call $put (f64.const -0.2495892950) (f64.const -0.3832854473) (f64.const 1.0845181219))
    (call $put (f64.const 1.7813504266) (f64.const 1.6178237031) (f64.const 0.8162655711))
    (call $put (f64.const -0.1985249206) (f64.const -0.8343333301) (f64.const 0.0538864941))
    (call $put (f64.const -1.7011985145) (f64.const -0.1263820964) (f64.const 0.4776976918))
    (call $put (f64.const -0.4319462812) (f64.const 1.4104420482) (f64.const 0.7886291537))
    (call $put (f64.const 0.2178372997) (f64.const -0.9499557344) (f64.const 0.0357871187))
    (call $put (f64.const -0.6294854565) (f64.const -1.3078893852) (f64.const 0.7653357688))
    (call $put (f64.const 1.7952608455) (f64.const 0.6281269104) (f64.const 0.2727652452))
    (call $put (f64.const 1.4168575317) (f64.const 1.0683357171) (f64.const 1.1016025378))
    (call $put (f64.const 1.4637371396) (f64.const 0.9463877418) (f64.const 1.1846214562))
    (call $put (f64.const -0.5263668798) (f64.const 1.7315156631) (f64.const 1.4428514068))
    (call $put (f64.const -1.2197352481) (f64.const 0.9144146579) (f64.const 1.0727263474))
    (call $put (f64.const -0.1389358881) (f64.const 0.1092805780) (f64.const 0.7350208828))
    (call $put (f64.const 1.5293954595) (f64.const 0.0030278255) (f64.const 1.2472867347))
    (call $put (f64.const -0.5258728625) (f64.const 1.3782633069) (f64.const 1.3495508831))
    (call $put (f64.const -0.1403562064) (f64.const 0.2437382535) (f64.const 1.3804956588))
    (call $put (f64.const 0.8055826339) (f64.const -0.0482092025) (f64.const 0.3327165165))
    (call $put (f64.const -0.6311979224) (f64.const 0.7184578971) (f64.const 0.2491045282))
    (call $put (f64.const 1.4685857879) (f64.const -0.8347049536) (f64.const 1.3670667538))
    (call $put (f64.const -0.6855727502) (f64.const 1.6465021616) (f64.const 1.0593087096))
    (call $put (f64.const 0.0152957411) (f64.const 0.0638919221) (f64.const 0.9771215985))
    (local.set $n (i32.const 25))
    (local.set $last (i64.const -1))

    ;; insertion sort, largest radius first (stable)
    (local.set $i (i32.const 1))
    (block $sdone
      (loop $sloop
        (br_if $sdone (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $p (i32.add (i32.const 8192) (i32.mul (local.get $i) (i32.const 24))))
        (local.set $kx (f64.load (local.get $p)))
        (local.set $ky (f64.load offset=8 (local.get $p)))
        (local.set $kr (f64.load offset=16 (local.get $p)))
        (local.set $j (i32.sub (local.get $i) (i32.const 1)))
        (block $wdone
          (loop $wloop
            (br_if $wdone (i32.lt_s (local.get $j) (i32.const 0)))
            (local.set $q (i32.add (i32.const 8192) (i32.mul (local.get $j) (i32.const 24))))
            (br_if $wdone (i32.eqz (f64.lt (f64.load offset=16 (local.get $q)) (local.get $kr))))
            (memory.copy (i32.add (local.get $q) (i32.const 24)) (local.get $q) (i32.const 24))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $wloop)))
        (local.set $q (i32.add (i32.const 8192) (i32.mul (i32.add (local.get $j) (i32.const 1)) (i32.const 24))))
        (f64.store (local.get $q) (local.get $kx))
        (f64.store offset=8 (local.get $q) (local.get $ky))
        (f64.store offset=16 (local.get $q) (local.get $kr))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $sloop)))

    (call $puts (i32.const 64) (i32.const 11))
    (call $put_int (i64.extend_i32_u (local.get $n)) (i32.const 0))
    (call $puts (i32.const 80) (i32.const 9))
    (call $bbox (local.get $n))
    (call $puts (i32.const 96) (i32.const 15))
    (call $fmt (f64.load (i32.const 7000)))
    (call $puts (i32.const 112) (i32.const 2))
    (call $fmt (f64.load (i32.const 7008)))
    (call $puts (i32.const 112) (i32.const 2))
    (call $fmt (f64.load (i32.const 7016)))
    (call $puts (i32.const 112) (i32.const 2))
    (call $fmt (f64.load (i32.const 7024)))
    (call $puts (i32.const 120) (i32.const 2))
    (local.set $n (call $remove_covered (local.get $n)))
    (call $puts (i32.const 128) (i32.const 10))
    (call $put_int (i64.extend_i32_u (local.get $n)) (i32.const 0))
    (call $puts (i32.const 144) (i32.const 45))

    (call $bbox (local.get $n))
    (local.set $minx (f64.load (i32.const 7000)))
    (local.set $maxx (f64.load (i32.const 7008)))
    (local.set $miny (f64.load (i32.const 7016)))
    (local.set $maxy (f64.load (i32.const 7024)))
    (local.set $scalex (f64.sub (local.get $maxx) (local.get $minx)))
    (local.set $scaley (f64.sub (local.get $maxy) (local.get $miny)))
    (local.set $i (i32.const 0))
    (block $cdone
      (loop $cloop
        (br_if $cdone (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $p (i32.add (i32.const 8192) (i32.mul (local.get $i) (i32.const 24))))
        (local.set $q (i32.add (i32.const 9216) (i32.mul (local.get $i) (i32.const 24))))
        (f64.store (local.get $q) (f64.sub (f64.load (local.get $p)) (local.get $minx)))
        (f64.store offset=8 (local.get $q) (f64.sub (f64.load offset=8 (local.get $p)) (local.get $miny)))
        (f64.store offset=16 (local.get $q)
          (f64.mul (f64.load offset=16 (local.get $p)) (f64.load offset=16 (local.get $p))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $cloop)))

    (block $fin
      (loop $points
        (local.set $pcount (i64.add (local.get $pcount) (i64.const 1)))
        (local.set $px (f64.mul (call $vdc (i64.sub (local.get $pcount) (i64.const 1)) (i64.const 2)) (local.get $scalex)))
        (local.set $py (f64.mul (call $vdc (i64.sub (local.get $pcount) (i64.const 1)) (i64.const 3)) (local.get $scaley)))
        (local.set $k (i32.const 0))
        (block $hit
          (loop $circ
            (br_if $hit (i32.ge_s (local.get $k) (local.get $n)))
            (local.set $q (i32.add (i32.const 9216) (i32.mul (local.get $k) (i32.const 24))))
            (local.set $dx (f64.sub (local.get $px) (f64.load (local.get $q))))
            (local.set $dy (f64.sub (local.get $py) (f64.load offset=8 (local.get $q))))
            (if (f64.le
                  (f64.add (f64.mul (local.get $dx) (local.get $dx)) (f64.mul (local.get $dy) (local.get $dy)))
                  (f64.load offset=16 (local.get $q)))
              (then
                (local.set $inside (i64.add (local.get $inside) (i64.const 1)))
                (br $hit)))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $circ)))
        (if (i64.eqz (i64.rem_u (local.get $pcount) (i64.const 100000)))
          (then
            (local.set $area
              (f64.mul
                (f64.mul
                  (f64.div (f64.convert_i64_s (local.get $inside)) (f64.convert_i64_s (local.get $pcount)))
                  (local.get $scalex))
                (local.get $scaley)))
            (call $puts (i32.const 208) (i32.const 8))
            (call $put_int (local.get $pcount) (i32.const 8))
            (call $puts (i32.const 224) (i32.const 17))
            (call $fmt (local.get $area))
            (call $putc (i32.const 10))
            (local.set $sc (i64.trunc_f64_s (f64.floor (f64.add (f64.mul (local.get $area) (f64.const 10000)) (f64.const 0.5)))))
            (br_if $fin (i64.eq (local.get $sc) (local.get $last)))
            (local.set $last (local.get $sc))))
        (br $points)))

    (call $puts (i32.const 256) (i32.const 25))
    (call $fixed4 (local.get $last))
    (call $putc (i32.const 10))
    (call $flush)))
