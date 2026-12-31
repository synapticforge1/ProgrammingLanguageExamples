;; Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. The coordinates are whole numbers, so i32 arithmetic gives the
;; same projections as the other languages' doubles.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024..   the three polygons, 5 vertices of (x, y) little-endian i32 each, 40 bytes apiece
  ;;   2048..   strings    4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $pmin (mut i32) (i32.const 0))
  (global $pmax (mut i32) (i32.const 0))

  ;; poly1 = {0,0} {0,2} {1,4} {2,2} {2,0}
  (data (i32.const 1024)
    "\00\00\00\00" "\00\00\00\00"  "\00\00\00\00" "\02\00\00\00"  "\01\00\00\00" "\04\00\00\00"
    "\02\00\00\00" "\02\00\00\00"  "\02\00\00\00" "\00\00\00\00")
  ;; poly2 = {4,0} {4,2} {5,4} {6,2} {6,0}
  (data (i32.const 1064)
    "\04\00\00\00" "\00\00\00\00"  "\04\00\00\00" "\02\00\00\00"  "\05\00\00\00" "\04\00\00\00"
    "\06\00\00\00" "\02\00\00\00"  "\06\00\00\00" "\00\00\00\00")
  ;; poly3 = {1,0} {1,2} {5,4} {9,2} {9,0}
  (data (i32.const 1104)
    "\01\00\00\00" "\00\00\00\00"  "\01\00\00\00" "\02\00\00\00"  "\05\00\00\00" "\04\00\00\00"
    "\09\00\00\00" "\02\00\00\00"  "\09\00\00\00" "\00\00\00\00")

  ;; strings: 2048 "poly1" 2053 "poly2" 2058 "poly3" 2063 " = " 2066 ", \n" 2069 " \n=> " 2074 " and "
  ;;          2079 " overlap? " 2089 "True" 2093 "False" 2098 "\n\n"
  (data (i32.const 2048) "poly1" "poly2" "poly3" " = " ", \0a" " \0a=> " " and " " overlap? " "True" "False" "\0a\0a")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- polygon access: vertex i of polygon p, coordinate 0 = x, 1 = y ----
  (func $coord (param $p i32) (param $i i32) (param $c i32) (result i32)
    (i32.load
      (i32.add (local.get $p)
        (i32.shl (i32.add (i32.shl (local.get $i) (i32.const 1)) (local.get $c)) (i32.const 2)))))

  ;; projection of polygon p onto axis (ax, ay): sets $pmin and $pmax
  (func $project (param $p i32) (param $ax i32) (param $ay i32)
    (local $i i32) (local $d i32)
    (local.set $d
      (i32.add (i32.mul (local.get $ax) (call $coord (local.get $p) (i32.const 0) (i32.const 0)))
               (i32.mul (local.get $ay) (call $coord (local.get $p) (i32.const 0) (i32.const 1)))))
    (global.set $pmin (local.get $d))
    (global.set $pmax (local.get $d))
    (local.set $i (i32.const 1))
    (loop $next
      (local.set $d
        (i32.add (i32.mul (local.get $ax) (call $coord (local.get $p) (local.get $i) (i32.const 0)))
                 (i32.mul (local.get $ay) (call $coord (local.get $p) (local.get $i) (i32.const 1)))))
      (if (i32.lt_s (local.get $d) (global.get $pmin))
        (then (global.set $pmin (local.get $d)))
        (else (if (i32.gt_s (local.get $d) (global.get $pmax))
          (then (global.set $pmax (local.get $d))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 5)))))

  ;; 1 when the projections of p1 and p2 onto the axes of polygon q all overlap, 0 at the first gap
  (func $axes_overlap (param $q i32) (param $p1 i32) (param $p2 i32) (result i32)
    (local $i i32) (local $j i32) (local $ax i32) (local $ay i32) (local $min1 i32) (local $max1 i32)
    (loop $next
      (local.set $j (select (i32.const 0) (i32.add (local.get $i) (i32.const 1))
                      (i32.eq (i32.add (local.get $i) (i32.const 1)) (i32.const 5))))
      ;; edge = v1 - v2, axis = (-edge.y, edge.x)
      (local.set $ax
        (i32.sub (call $coord (local.get $q) (local.get $j) (i32.const 1))
                 (call $coord (local.get $q) (local.get $i) (i32.const 1))))
      (local.set $ay
        (i32.sub (call $coord (local.get $q) (local.get $i) (i32.const 0))
                 (call $coord (local.get $q) (local.get $j) (i32.const 0))))
      (call $project (local.get $p1) (local.get $ax) (local.get $ay))
      (local.set $min1 (global.get $pmin))
      (local.set $max1 (global.get $pmax))
      (call $project (local.get $p2) (local.get $ax) (local.get $ay))
      (if (i32.or (i32.lt_s (local.get $max1) (global.get $pmin))
                  (i32.lt_s (global.get $pmax) (local.get $min1)))
        (then (return (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 5))))
    (i32.const 1))

  (func $polygons_overlap (param $p1 i32) (param $p2 i32) (result i32)
    (if (i32.eqz (call $axes_overlap (local.get $p1) (local.get $p1) (local.get $p2)))
      (then (return (i32.const 0))))
    (call $axes_overlap (local.get $p2) (local.get $p1) (local.get $p2)))

  (func $put_poly (param $p i32) (local $i i32)
    (call $putc (i32.const 123))
    (loop $next
      (if (local.get $i) (then (call $putc (i32.const 44)) (call $putc (i32.const 32))))
      (call $putc (i32.const 123))
      (call $put_int (call $coord (local.get $p) (local.get $i) (i32.const 0)))
      (call $putc (i32.const 44)) (call $putc (i32.const 32))
      (call $put_int (call $coord (local.get $p) (local.get $i) (i32.const 1)))
      (call $putc (i32.const 125))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 5))))
    (call $putc (i32.const 125)))

  ;; n1 and n2 are the addresses of the 5-byte names; p1 and p2 the polygons
  (func $report (param $n1 i32) (param $p1 i32) (param $n2 i32) (param $p2 i32)
    (call $put_str (local.get $n1) (i32.const 5))
    (call $put_str (i32.const 2063) (i32.const 3))
    (call $put_poly (local.get $p1))
    (call $put_str (i32.const 2066) (i32.const 3))
    (call $put_str (local.get $n2) (i32.const 5))
    (call $put_str (i32.const 2063) (i32.const 3))
    (call $put_poly (local.get $p2))
    (call $put_str (i32.const 2069) (i32.const 5))
    (call $put_str (local.get $n1) (i32.const 5))
    (call $put_str (i32.const 2074) (i32.const 5))
    (call $put_str (local.get $n2) (i32.const 5))
    (call $put_str (i32.const 2079) (i32.const 10))
    (if (call $polygons_overlap (local.get $p1) (local.get $p2))
      (then (call $put_str (i32.const 2089) (i32.const 4)))
      (else (call $put_str (i32.const 2093) (i32.const 5))))
    (call $put_str (i32.const 2098) (i32.const 2)))

  (func $main (export "_start")
    (call $report (i32.const 2048) (i32.const 1024) (i32.const 2053) (i32.const 1064))
    (call $report (i32.const 2048) (i32.const 1024) (i32.const 2058) (i32.const 1104))
    (call $report (i32.const 2053) (i32.const 1064) (i32.const 2058) (i32.const 1104))
    (call $flush))
)
